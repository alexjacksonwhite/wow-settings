local addonName, DF = ...








local pairs, ipairs, type, tostring = pairs, ipairs, type, tostring
local tinsert, wipe = table.insert, wipe
local format = string.format
local date, time = date, time

local DebugConsole = {}
DF.DebugConsole = DebugConsole





local SEVERITY = {
    INFO  = { level = 1, label = "INFO",  color = "|cff88ccff" },
    WARN  = { level = 2, label = "WARN",  color = "|cffffff66" },
    ERROR = { level = 3, label = "ERROR", color = "|cffff6666" },
}

















local CATEGORY_GROUPS = {
    {
        name = "Frames & Layout",
        categories = {
            { key = "ROSTER",     desc = "Group composition changes, throttling, sorting decisions" },
            { key = "RAIDPOS",    desc = "Raid container position writes (jumping/stuck-position bug)" },
            { key = "POSITION",   desc = "Secure position handler trigger and snippet runs" },
            { key = "LAYOUT",     desc = "Frame size, spacing, growth direction, container resize" },
            { key = "HEADERS",    desc = "Secure header creation, attributes and re-anchoring" },
            { key = "VISIBILITY", desc = "Header show/hide and state-driver changes" },
            { key = "HEALTH",     desc = "Health bar value writes, including Reduced Max Health" },
            { key = "FLATRAID",   desc = "Flat raid layout and sorting", noisy = true },
            { key = "FRAMESORT",  desc = "FrameSort addon integration" },



            { key = "SECURESORT", desc = "Spec cache, inspect queue and the raid geometry calculators" },


            { key = "RANGE",      desc = "Range fading checks and cache decisions", noisy = true },
            { key = "PINNED",     desc = "Pinned frames init, layout changes, boss handler, test mode" },



            { key = "APPLY",      desc = "Apply scheduler: sweep requests, drain order, combat re-queue" },
        },
    },
    {
        name = "Profiles",
        categories = {
            { key = "PROFILE",     desc = "Profile load, save, switch, full refresh" },
            { key = "AUTOPROFILE", desc = "Auto-profile evaluation and runtime overlay" },
        },
    },
    {
        name = "Auras",
        categories = {
            { key = "AD",            desc = "Aura Designer (incl. sounds)" },
            { key = "DISPEL",        desc = "Dispel overlay binds and colour resolution" },




            { key = "AURAROW",       desc = "Aura row drivers: rebuild vs tuning vs style, retargets" },
            { key = "AURACONTAINER", desc = "12.1 AuraContainer factory (build, filters, capability gate)" },




            { key = "IDGATE",        desc = "Identity gate: park/hide verdicts with reasons, latches, recovery" },
            { key = "UNITSCAN",      desc = "Stale-container recorder: wrong-unit and not-listening containers, with durations" },







            { key = "TOOLTIP",       desc = "Frame/binding tooltips: which path decided, and what it decided" },





            { key = "FILTER",        desc = "Filter registry: custom filter import, scrub and reference rewrites" },
        },
    },
    {
        name = "Other",
        categories = {
            { key = "API",          desc = "External API callback fires (OnFramesSorted, etc.)" },
            { key = "CLICK",        desc = "Click-casting binding apply, hover, PreClick state" },
            { key = "PET",          desc = "Pet frame lifecycle and visibility" },
            { key = "PING",         desc = "Ping icon mirror: Blizzard icon hooks, pings received and cleared" },
            { key = "POPUP",        desc = "Popup and dialog config errors" },
            { key = "ROLE",         desc = "Role icon show/hide decisions and combat transitions" },
            { key = "SCRIPT",       desc = "Lua script errors and pcall failures" },
            { key = "SYSTEM",       desc = "Reload separators and init confirmation" },
            { key = "TARGETEDLIST", desc = "Targeted List cast pickup + why a cast was dropped, stop, interrupter lookup" },
            { key = "PERSONALTARGET", desc = "Personal Targeted Spells: cast pickup, target changes, and why a cast was skipped" },
            { key = "GUI",          desc = "Settings window internals — slider drag paths, relayout" },

            { key = "SEARCH",       desc = "Settings search: breadcrumb resolution and navigation failures" },


            { key = "COLORPICKER",  desc = "Colour picker handover to/from Blizzard's picker", noisy = true },


            { key = "TD",           desc = "Text Designer render and mirror state", noisy = true },
            { key = "TEXTURE",      desc = "Texture and atlas resolution, including missing-file fallback" },
            { key = "ATTENTION",    desc = "Needs attention checks that failed to evaluate" },
        },
    },
}












local function seedNoisyFilters(filters)
    for _, group in ipairs(CATEGORY_GROUPS) do
        for _, cat in ipairs(group.categories) do
            if cat.noisy and filters[cat.key] == nil then
                filters[cat.key] = false
            end
        end
    end
    return filters
end

local DEFAULTS = {
    enabled = false,
    logLevel = "INFO",
    maxLines = 10000,
    chatEcho = false,
    filters = {},




    logMaxAgeDays = 7,
}









local debugDb
local debugLog
local knownCategories = {}



local categoriesDirty = true
local liveEditBox
local needsRefresh = false














function DebugConsole:ApplyDefaultFilters()
    if not debugDb or not debugDb.filters then return false end
    local filters = debugDb.filters
    for k in pairs(filters) do filters[k] = nil end
    for _, group in ipairs(CATEGORY_GROUPS) do
        for _, cat in ipairs(group.categories) do
            filters[cat.key] = not cat.noisy
        end
    end
    return true
end





function DebugConsole:Init()

    if not DandersFramesDB_v2.debug then
        DandersFramesDB_v2.debug = {}
    end


    for key, value in pairs(DEFAULTS) do
        if DandersFramesDB_v2.debug[key] == nil then
            if type(value) == "table" then
                DandersFramesDB_v2.debug[key] = {}
            else
                DandersFramesDB_v2.debug[key] = value
            end
        end
    end




    seedNoisyFilters(DandersFramesDB_v2.debug.filters)


    if not DandersFramesDB_v2.debugLog then
        DandersFramesDB_v2.debugLog = {}
    end


    debugDb = DandersFramesDB_v2.debug
    debugLog = DandersFramesDB_v2.debugLog




    local maxAge = debugDb.logMaxAgeDays or 0


    if #debugLog > 0 and not debugDb.logStamp then
        debugDb.logStamp = time()
    end
    if maxAge > 0 and #debugLog > 0 and debugDb.logStamp then
        local age = time() - debugDb.logStamp
        if age > maxAge * 86400 then
            local dropped = #debugLog
            wipe(debugLog)
            debugDb.logStamp = nil



            if debugDb.enabled then
                self:Log("INFO", "SYSTEM",
                    "Cleared %d log entries older than %d day(s)", dropped, maxAge)
            end
        end
    end


    categoriesDirty = true






    if #debugLog > 0 and debugDb.enabled then
        tinsert(debugLog, {
            date("%H:%M:%S"),
            "INFO",
            "SYSTEM",
            "--- UI Reload ---"
        })


        debugDb.logStamp = time()
        self:PruneLog()
    end


    if debugDb.enabled then
        self:Log("INFO", "SYSTEM", "Debug Console initialized (enabled=%s, logLevel=%s, entries=%d)",
            tostring(debugDb.enabled), tostring(debugDb.logLevel), #debugLog)
    end
end










local function IsCategoryLogged(category)
    local filters = debugDb and debugDb.filters
    if not filters or not category then return true end
    return filters[category] ~= false
end






function DF:DebugActive(category)
    if not debugDb or not debugDb.enabled then return false end
    return IsCategoryLogged(category)
end






local isSecretValue = _G.issecretvalue or function() return false end













function DF:MakeDebugPrinter(category)
    return function(...)
        if not DF:DebugActive(category) then return end
        local n = select("#", ...)
        if n == 0 then return end
        local parts = {}
        for i = 1, n do
            local v = select(i, ...)
            parts[i] = isSecretValue(v) and "<secret>" or tostring(v)
        end
        DF:Debug(category, "%s", table.concat(parts, " "))
    end
end

function DF:Debug(category, fmt, ...)
    if not debugDb or not debugDb.enabled then return end
    if not IsCategoryLogged(category) then return end
    DebugConsole:Log("INFO", category, fmt, ...)
end

function DF:DebugWarn(category, fmt, ...)
    if not debugDb or not debugDb.enabled then return end
    if not IsCategoryLogged(category) then return end
    DebugConsole:Log("WARN", category, fmt, ...)
end

function DF:DebugError(category, fmt, ...)
    if not debugDb or not debugDb.enabled then return end
    if not IsCategoryLogged(category) then return end
    DebugConsole:Log("ERROR", category, fmt, ...)
end








local function sanitizeLogMessage(msg)
    if msg == nil then return "nil" end
    if type(msg) ~= "string" then
        msg = tostring(msg)
    end
    if isSecretValue(msg) then
        return "<SECRET — log arg was a secret value>"
    end
    return msg
end

function DebugConsole:Log(level, category, fmt, ...)








    local minLevel = SEVERITY[(debugDb and debugDb.logLevel) or "INFO"]
    local thisLevel = SEVERITY[level]
    if minLevel and thisLevel and thisLevel.level < minLevel.level then return end




    local msg
    if select("#", ...) > 0 then
        local ok, result = pcall(format, fmt, ...)
        msg = ok and result or (tostring(fmt) .. " [format error]")
    else
        msg = tostring(fmt)
    end
    msg = sanitizeLogMessage(msg)


    local entry = {
        date("%H:%M:%S"),
        level,
        category or "GENERAL",
        msg,
    }

    tinsert(debugLog, entry)



    if debugDb then debugDb.logStamp = time() end


    local cat = entry[3]
    if not knownCategories[cat] then
        knownCategories[cat] = true

    end


    self:PruneLog()


    if debugDb.chatEcho then
        local sev = SEVERITY[level] or SEVERITY.INFO
        print(format("%s[DF %s]|r [%s] %s", sev.color, sev.label, cat, msg))
    end


    if liveEditBox then
        needsRefresh = true

        if not self.refreshTimer then
            self.refreshTimer = C_Timer.NewTimer(0.05, function()
                self.refreshTimer = nil
                if needsRefresh and liveEditBox then
                    self:RefreshDisplay()
                end
            end)
        end
    end
end











local PRUNE_OVERSHOOT = 500

function DebugConsole:PruneLog()
    if not debugLog or not debugDb then return end
    local maxLines = debugDb.maxLines or 500
    if #debugLog <= maxLines + PRUNE_OVERSHOOT then return end

    local total = #debugLog
    local excess = total - maxLines











    local drop, remaining = {}, excess
    for i = 1, total do
        if remaining == 0 then break end
        if debugLog[i][2] == "INFO" then
            drop[i] = true
            remaining = remaining - 1
        end
    end
    if remaining > 0 then
        for i = 1, total do
            if remaining == 0 then break end
            if not drop[i] then
                drop[i] = true
                remaining = remaining - 1
            end
        end
    end


    local write = 1
    for read = 1, total do
        if not drop[read] then
            debugLog[write] = debugLog[read]
            write = write + 1
        end
    end
    for i = total, write, -1 do
        debugLog[i] = nil
    end
end

function DebugConsole:ClearLog()
    if debugLog then
        wipe(debugLog)
    end
    if debugDb then debugDb.logStamp = nil end
    wipe(knownCategories)
    categoriesDirty = false
    if liveEditBox then
        self:RefreshDisplay()
    end
end

function DebugConsole:SetEnabled(enabled)
    if debugDb then
        debugDb.enabled = enabled
    end





end


















local MAX_RENDER_LINES = 1000




local function FormatLogEntry(entry, colored)
    local timestamp = entry[1] or "??:??:??"
    local level     = entry[2] or "INFO"
    local category  = entry[3] or "GENERAL"
    local message   = entry[4]
    if message == nil then
        message = "<nil>"
    elseif type(message) ~= "string" then
        message = tostring(message) or "<nonstring>"
    end
    if isSecretValue(message) then
        message = "<SECRET — legacy tainted entry>"
    end
    if type(timestamp) ~= "string" or isSecretValue(timestamp) then
        timestamp = "??:??:??"
    end
    if type(category) ~= "string" or isSecretValue(category) then
        category = "GENERAL"
    end




















    message = (message:gsub("|", "||"):gsub("[%z\1-\31]", "?"))
    category = (category:gsub("|", "||"))
    local sev = SEVERITY[level] or SEVERITY.INFO
    local ok, formatted
    if colored then
        ok, formatted = pcall(format, "%s %s[%s]|r [%s] %s",
            timestamp, sev.color or "|cffffffff", sev.label, category, message)
    else
        ok, formatted = pcall(format, "%s [%s] [%s] %s",
            timestamp, type(level) == "string" and level or "INFO", category, message)
    end
    if ok and not isSecretValue(formatted) then
        return formatted
    end
    return timestamp .. " [" .. (sev.label or "?") .. "] [" .. category .. "] <unrenderable entry>"
end





local function CollectFilteredLines(cap, colored)
    local minLevel = SEVERITY[(debugDb and debugDb.logLevel) or "INFO"]
    if not minLevel then minLevel = SEVERITY.INFO end
    local minLevelNum = minLevel.level
    local filters = (debugDb and debugDb.filters) or {}
    local lines, matched = {}, 0
    for i = #debugLog, 1, -1 do
        local entry = debugLog[i]
        local sev = SEVERITY[entry[2]]
        if sev and sev.level >= minLevelNum then



            local category = entry[3]
            if type(category) ~= "string" or isSecretValue(category) then
                category = "GENERAL"
            end
            if filters[category] ~= false then
                matched = matched + 1
                if #lines < cap then
                    lines[#lines + 1] = FormatLogEntry(entry, colored)
                end
            end
        end
    end

    local n = #lines
    for i = 1, math.floor(n / 2) do
        lines[i], lines[n + 1 - i] = lines[n + 1 - i], lines[i]
    end
    return lines, matched
end

function DebugConsole:RefreshDisplay()
    needsRefresh = false
    if not liveEditBox or not debugLog then return end

    local lines, matched = CollectFilteredLines(MAX_RENDER_LINES, true)
    if matched > #lines then
        tinsert(lines, 1, format(
            "|cff666666… %d older matching lines held back (newest %d shown — Copy to Clipboard exports every part, or narrow the filters)|r",
            matched - #lines, #lines))
    end

    local text = #lines > 0 and table.concat(lines, "\n") or "|cff666666No log entries match current filters.|r"
    liveEditBox:SetText(text)



    local numLines = 1
    for _ in text:gmatch("\n") do numLines = numLines + 1 end
    local _, fontSize = liveEditBox:GetFont()
    local lineHeight = (fontSize or 10) + 2
    liveEditBox:SetHeight(math.max(390, numLines * lineHeight + 10))


    local scrollFrame = liveEditBox:GetParent()
    if scrollFrame and scrollFrame.SetVerticalScroll then
        C_Timer.After(0.02, function()
            if scrollFrame and scrollFrame.GetVerticalScrollRange then
                scrollFrame:SetVerticalScroll(scrollFrame:GetVerticalScrollRange())
            end
        end)
    end
end

function DebugConsole:SetLiveEditBox(editBox)
    liveEditBox = editBox
    if editBox then
        self:RefreshDisplay()
    end
end





function DebugConsole:GetKnownCategories()


    if categoriesDirty then
        categoriesDirty = false
        wipe(knownCategories)
        if debugLog then
            for _, entry in ipairs(debugLog) do
                local cat = entry[3]
                if cat and cat ~= "" then
                    knownCategories[cat] = true
                end
            end
        end
    end
    return knownCategories
end



function DebugConsole:GetCategoryGroups()
    return CATEGORY_GROUPS
end




function DebugConsole:GetRegisteredCategorySet()
    local set = {}
    for _, group in ipairs(CATEGORY_GROUPS) do
        for _, cat in ipairs(group.categories) do
            set[cat.key] = true
        end
    end
    return set
end

function DebugConsole:GetLogEntryCount()
    return debugLog and #debugLog or 0
end












function DebugConsole:GetExportChunks()
    if not debugLog then return { "No debug log available." } end

    local entries = CollectFilteredLines(math.huge, false)
    local total = #entries
    local numChunks = math.max(1, math.ceil(total / MAX_RENDER_LINES))
    local chunks = {}
    for c = 1, numChunks do
        local first = (c - 1) * MAX_RENDER_LINES + 1
        local last  = math.min(total, c * MAX_RENDER_LINES)
        local result = {}
        tinsert(result, "DandersFrames Debug Log")
        tinsert(result, "Version: " .. (DF.VERSION or "unknown"))
        tinsert(result, "Exported: " .. date("%Y-%m-%d %H:%M:%S"))
        if numChunks > 1 then
            tinsert(result, ("Part %d of %d — lines %d-%d of %d matched (%d total in log)")
                :format(c, numChunks, first, last, total, #debugLog))
        else
            tinsert(result, "Entries: " .. total .. " (filtered from " .. #debugLog .. " total)")
        end
        tinsert(result, "Min Level: " .. (debugDb and debugDb.logLevel or "INFO"))
        tinsert(result, "========================================")
        tinsert(result, "")
        for i = first, last do
            result[#result + 1] = entries[i]
        end
        chunks[#chunks + 1] = table.concat(result, "\n")
    end
    return chunks
end
