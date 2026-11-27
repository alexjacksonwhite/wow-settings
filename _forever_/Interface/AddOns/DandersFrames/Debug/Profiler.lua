local addonName, DF = ...
























local debugprofilestop = debugprofilestop
local collectgarbage = collectgarbage
local format = string.format
local sort = table.sort
local floor = math.floor
local max = math.max
local wipe = wipe
local pairs = pairs
local ipairs = ipairs
local tostring = tostring
local CreateFrame = CreateFrame




local tickRef = { 0 }























local callDepth = 0
local childMs = {}
local childN  = {}





local Profiler = {
    active = false,
    startTime = 0,
    stopTime = 0,
    combatAuto = false,
    splitByFrame = false,
    viewMode = "functions",
    overheadMs = 0,
    data = {},
    tickStats = {},
    originals = {},
    eventData = {},
    eventOriginals = {},
    updateData = {},
    sortColumn = "total",
    sortDesc = true,
}

DF.Profiler = Profiler










local combatFrame = CreateFrame("Frame")
combatFrame:Hide()




local tickFrame = CreateFrame("Frame")
tickFrame:Hide()
tickFrame:SetScript("OnUpdate", function()
    tickRef[1] = tickRef[1] + 1


    callDepth = 0
end)






























local onUpdateRegistry = {}
local onUpdateLabels = {}
local onUpdateDFCheck = {}
local onUpdateWrapped = {}
local installingOnUpdate = false











local function IsDFFrame(frame)
    local cached = onUpdateDFCheck[frame]
    if cached ~= nil then return cached end

    local walker = frame
    local depth = 0
    while walker and depth < 32 do


        local ok, name = pcall(walker.GetName, walker)
        if ok and name then
            local p2 = name:sub(1, 2)
            local p7 = name:sub(1, 7)
            if p7 == "Danders" or p2 == "DF" then
                onUpdateDFCheck[frame] = true
                return true
            end
        end
        local ok2, parent = pcall(walker.GetParent, walker)
        walker = (ok2 and parent) or nil
        depth = depth + 1
    end

    onUpdateDFCheck[frame] = false
    return false
end





local function ResolveFrameLabel(frame)
    local existing = onUpdateLabels[frame]
    if existing then return existing end
    local label
    if frame.GetDebugName then
        label = frame:GetDebugName()
    end
    if (not label or label == "") and frame.GetName then
        label = frame:GetName()
    end
    if not label or label == "" then
        label = "<anon:" .. tostring(frame):match("0x[%x]+") .. ">"
    end
    onUpdateLabels[frame] = label
    return label
end




local WrapFrameOnUpdate


















local onUpdateHookEnabled = nil
Profiler.onUpdateHookEnabled = onUpdateHookEnabled

local frameMeta = getmetatable(CreateFrame("Frame")).__index
hooksecurefunc(frameMeta, "SetScript", function(frame, scriptType, handler)
    if onUpdateHookEnabled == false then return end
    if installingOnUpdate then return end
    if scriptType ~= "OnUpdate" then return end
    if not IsDFFrame(frame) then return end

    if handler then
        onUpdateRegistry[frame] = handler
        ResolveFrameLabel(frame)






        if Profiler.active and WrapFrameOnUpdate
            and frame ~= tickFrame and frame ~= Profiler.frame then
            WrapFrameOnUpdate(frame, handler)
        end
    else

        onUpdateRegistry[frame] = nil
        if onUpdateWrapped[frame] then
            onUpdateWrapped[frame] = nil
        end
    end
end)


local hookSettingFrame = CreateFrame("Frame")
hookSettingFrame:RegisterEvent("ADDON_LOADED")
hookSettingFrame:SetScript("OnEvent", function(self, _, loadedAddon)
    if loadedAddon ~= addonName then return end
    self:UnregisterEvent("ADDON_LOADED")
    onUpdateHookEnabled = (DandersFramesDB_v2
        and DandersFramesDB_v2.profilerOnUpdateHook == true) or false
    Profiler.onUpdateHookEnabled = onUpdateHookEnabled
    if not onUpdateHookEnabled then


        wipe(onUpdateRegistry)
        wipe(onUpdateLabels)
        wipe(onUpdateDFCheck)
    end
end)

combatFrame:SetScript("OnEvent", function(self, event)
    if event == "PLAYER_REGEN_DISABLED" then

        if not Profiler.active then
            Profiler:Start()
            if Profiler.frame and Profiler.frame:IsShown() and Profiler.UpdateUI then
                Profiler.UpdateUI()
            end
        end
    elseif event == "PLAYER_REGEN_ENABLED" then

        if Profiler.active then
            Profiler:Stop()
            Profiler:PrintResults()
            if Profiler.frame and Profiler.frame:IsShown() and Profiler.UpdateUI then
                Profiler.UpdateUI()
            end
        end
    end
end)

function Profiler:SetCombatAuto(enabled)
    self.combatAuto = enabled
    if enabled then
        combatFrame:RegisterEvent("PLAYER_REGEN_DISABLED")
        combatFrame:RegisterEvent("PLAYER_REGEN_ENABLED")
        DF:Say("Combat auto-profile |cff00ff00ON|r — will start on combat, stop + print on combat end.")
    else
        combatFrame:UnregisterEvent("PLAYER_REGEN_DISABLED")
        combatFrame:UnregisterEvent("PLAYER_REGEN_ENABLED")
        DF:Say("Combat auto-profile |cffff4444OFF|r")
    end
end








local PROFILED_FUNCTIONS = {



    "UpdateUnitFrame",
    "UpdateHealthFast",
    "UpdatePower",
    "UpdateName",
    "UpdateFrame",
    "UpdateResourceBar",





    "UpdateAuras_Enhanced",
    "RebuildDirectFilterStrings",
    "DriveBuffFactory",
    "DriveDebuffFactory",
    "DriveDefensiveFactory",
    "DriveMissingBuffFactory",
    "RefreshFactoryRows",
    "BuildAuraRowConfig",
    "BuildDebuffFilterRecords",
    "FilterRegistry.ResolveSelection",
    "FilterRegistry.SelectionSignature",




    "UpdateDispelOverlay",
    "UpdateDispelGradientHealth",
    "UpdateAllDispelOverlays",




    "UpdateAbsorb",
    "UpdateHealAbsorb",
    "UpdateHealPrediction",




    "UpdateRange",
    "UpdatePetRange",
    "RefreshRangeSpell",




    "UpdateHighlights",
    "UpdateAnimatedBorder",
    "ApplyDeadFade",
    "ApplyHealthColors",
    "ApplyHealthFadeAlpha",
    "UpdateHealthFade",
    "UpdatePetHealthFade",




    "UpdateRoleIcon",
    "UpdateLeaderIcon",
    "UpdateRaidTargetIcon",
    "UpdateReadyCheckIcon",
    "UpdateCenterStatusIcon",
    "UpdateSummonIcon",
    "UpdateResurrectionIcon",
    "UpdatePhasedIcon",
    "UpdateAFKIcon",
    "UpdateVehicleIcon",
    "UpdateRaidRoleIcon",
    "UpdateAllStatusIcons",
    "UpdateRestedIndicator",




    "UpdateMissingBuffIcon",
    "UpdateExternalDefIcon",
    "UpdateDefensiveBar",




    "GetADTrackedSpellIDs",
    "GetClaimedDebuffCategories",
    "BuildADIdentityFilters",
    "AuraDesigner.Factory.SyncFrame",
    "AuraDesigner.Factory.ClearFrame",


























    "UpdateTextDesigner",
    "TextDesigner.Render.UpdateFrame",
    "TextDesigner.Resolver.Resolve",









    "UpdatePetFrame",
    "UpdatePetHealth",
    "UpdatePetName",
    "ApplyPetFrameStyle",




    "ApplyFrameLayout",
    "ApplyFrameStyle",
    "FullFrameRefresh",




    "UpdateAllFrames",
    "UpdateAllPetFrames",
    "UpdateAllRaidPetFrames",
    "UpdateAllPetFramePositions",
    "UpdateAllAuras",
    "UpdateAllMissingBuffIcons",
    "UpdateAllFramesStatusIcons",
    "UpdateAllRoleIcons",
    "UpdateAllDefensiveBars",
    "UpdateAllElementAppearances",
    "UpdateAllFrameAppearances",
    "RefreshLiveFrames",
    "RefreshAllVisibleFrames",
    "RefreshAllHeaderChildFrames",
    "UpdateLiveRaidFrames",




    "ProcessRosterUpdate",
    "ProcessRoleUpdate",
    "RebuildUnitFrameMap",
    "UpdateRaidGroupOrderAttributes",
    "ApplyRaidGroupSorting",
    "ApplyPartyGroupSorting",




    "UpdatePowerEventRegistration",
    "UpdateAllPowerEventRegistration",




    "UpdateBlizzardFrameVisibility",






































    "UpdateAll",
    "ApplyHeaderSettings",
    "UpdateRaidLayout",
    "ThrottledUpdateAll",





    "UpdateAll_Now",
    "UpdateAllFrames_Now",
    "RefreshAllVisibleFrames_Now",
    "ApplyHeaderSettings_Now",
    "UpdateRaidLayout_Now",

    "FullProfileRefresh",
    "GUI.PageRefreshStates",














    "Search.BuildFullRegistry",
    "Search.BuildFullRegistryBudgeted",





    "Search.RefreshFilter",
    "Search._FilterCompute",
    "Search.CompileQuery",
    "Search.MatchEntries",
    "Search._MatchIndex",
    "Search._FilterPage",


    "Search.Find",
    "Search.ShowResults",
    "ChangedSettings.BuildReport",

    "LightweightUpdateFrameSize",
    "LightweightUpdateFrameSpacing",
    "LightweightUpdateRaidLayout",
    "LightweightUpdateFrameScale",
    "LightweightUpdateFontShadows",
    "LightweightUpdatePowerBarSize",
    "LightweightUpdateBorder",
    "LightweightUpdateIconPosition",
    "LightweightUpdateIconAlpha",
    "LightweightUpdateAuraPosition",
    "LightweightUpdateHighlight",
    "LightweightUpdatePowerBarPosition",
    "LightweightUpdateAbsorbBar",
    "LightweightUpdateHealAbsorbBar",
    "LightweightUpdateDispelOverlay",
    "LightweightUpdateDefensiveIcons",
    "LightweightUpdateMissingBuff",
    "LightweightUpdateGroupLabels",
    "LightweightUpdateAuraStackText",
    "LightweightUpdateAuraDurationText",
    "LightweightUpdateAuraBorder",
    "LightweightUpdateFrameLevel",
    "LightweightUpdateHealthColor",
    "LightweightUpdateBackgroundColor",
    "LightweightUpdateBorderColor",
    "LightweightUpdateAbsorbBarColor",
    "LightweightUpdateReducedMaxHealthColor",
    "LightweightUpdateHealAbsorbBarColor",
    "LightweightUpdateSelectionHighlightColor",
    "LightweightUpdateMissingBuffBorderColor",
    "LightweightUpdateDefensiveIconColors",
    "LightweightUpdateGroupLabelColor",
    "LightweightUpdateResourceBarBackgroundColor",
    "LightweightUpdateResourceBarBorder",
    "LightweightUpdateResourceBarBorderColor",
    "LightweightUpdateResourceBarFrameLevel",

    "LightweightUpdatePetFrames",

    "LightweightUpdateTargetedListBarColor",
    "LightweightUpdateTargetedListBorderColor",
    "LightweightUpdateTargetedListHighlightColor",



    "LightweightPositionPartyTestFrames",
    "LightweightPositionRaidTestFrames",
    "LightweightPositionRaidTestFramesFlat",
    "LightweightUpdateTestFrameCount",
}








local PROFILED_EVENT_DISPATCHERS = {


    { container = DF, key = "_RouteRosterEvent",   source = "Roster" },


    { container = DF, key = "_MainEventDispatcher", source = "Main" },
}





local function CommaNumber(n)
    local s = tostring(floor(n))
    return s:reverse():gsub("(%d%d%d)", "%1,"):reverse():gsub("^,", "")
end

local function FormatMs(ms)
    if ms >= 1000 then
        return format("%.1fs", ms / 1000)
    elseif ms >= 0.1 then
        return format("%.1f", ms)
    else
        return format("%.2f", ms)
    end
end

local function FormatUs(ms)
    local us = ms * 1000
    if us >= 100 then return format("%.0f", us)
    elseif us >= 10 then return format("%.1f", us)
    else return format("%.2f", us) end
end



local function FormatBytes(b)
    if b <= 0 then return "·" end
    if b >= 1024 * 10 then
        return format("%.0fk", b / 1024)
    elseif b >= 1024 then
        return format("%.1fk", b / 1024)
    elseif b >= 100 then
        return format("%.0f", b)
    else
        return format("%.0f", b)
    end
end

local function FormatPeak(n)
    if n <= 0 then return "·" end
    if n >= 1000 then return format("%.1fk", n / 1000) end
    return tostring(n)
end

local function FormatElapsed(seconds)
    if seconds >= 60 then
        return format("%dm %ds", floor(seconds / 60), floor(seconds % 60))
    else
        return format("%.1fs", seconds)
    end
end









































local CAL_BATCHES = 25
local CAL_ITERS = 80

local function CalibrateOverhead()
    local noop = function() end
    local dummy = {}



    local function measureOnce(selfArg, a1, ...)
        local t0 = debugprofilestop()
        local r1, r2, r3, r4, r5 = noop(selfArg, a1, ...)
        return debugprofilestop() - t0
    end


    for _ = 1, CAL_ITERS do measureOnce(dummy, 1) end

    local best
    for _ = 1, CAL_BATCHES do
        local sum = 0
        for _ = 1, CAL_ITERS do
            sum = sum + measureOnce(dummy, 1)
        end
        local mean = sum / CAL_ITERS
        if not best or mean < best then best = mean end
    end

    return best or 0
end








local function Corrected(totalMs, selfMs, ownCalls, deepCalls)
    local oh = Profiler.overheadMs
    if oh <= 0 then return totalMs, selfMs end
    local t = totalMs - oh * (ownCalls + (deepCalls or 0))
    local s = selfMs - oh * ownCalls
    if t < 0 then t = 0 end
    if s < 0 then s = 0 end
    if s > t then s = t end
    return t, s
end












local function ResolveFunctionPath(path)
    local container = DF
    local lastDot = 1
    while true do
        local dot = path:find(".", lastDot, true)
        if not dot then
            local key = path:sub(lastDot)
            return container, key, container[key]
        end
        local segment = path:sub(lastDot, dot - 1)
        container = container[segment]
        if type(container) ~= "table" then return nil end
        lastDot = dot + 1
    end
end






WrapFrameOnUpdate = function(frame, original)
    if onUpdateWrapped[frame] then return end

    local label = ResolveFrameLabel(frame)
    local stats = Profiler.updateData[label]
    if not stats then
        stats = { calls = 0, total = 0, selfMs = 0, descN = 0, max = 0, mem = 0 }
        Profiler.updateData[label] = stats
    end

    local wrapped = function(self, elapsed, ...)





        local d = callDepth + 1
        callDepth = d
        childMs[d] = 0
        childN[d] = 0

        local m0 = collectgarbage("count")
        local t0 = debugprofilestop()
        original(self, elapsed, ...)
        local elapsedMs = debugprofilestop() - t0
        local mDelta = collectgarbage("count") - m0
        if mDelta < 0 then mDelta = 0 end

        local ct, cn = childMs[d], childN[d]
        callDepth = d - 1
        if d > 1 then
            childMs[d - 1] = childMs[d - 1] + elapsedMs
            childN[d - 1] = childN[d - 1] + cn + 1
        end
        local selfDelta = elapsedMs - ct
        if selfDelta < 0 then selfDelta = 0 end

        stats.calls = stats.calls + 1
        stats.total = stats.total + elapsedMs
        stats.selfMs = stats.selfMs + selfDelta
        stats.descN = stats.descN + cn
        stats.mem = stats.mem + mDelta
        if elapsedMs > stats.max then stats.max = elapsedMs end
    end

    onUpdateWrapped[frame] = { original = original, wrapped = wrapped }

    installingOnUpdate = true
    frame:SetScript("OnUpdate", wrapped)
    installingOnUpdate = false
end

function Profiler:Start()
    if self.active then
        DF:Say("Already recording.")
        return
    end





    self.overheadMs = CalibrateOverhead()

    self.active = true
    self.startTime = debugprofilestop()
    self.stopTime = 0
    self:_SnapshotContainerStats()
    self.containerDelta = nil
    wipe(self.data)
    wipe(self.tickStats)
    wipe(self.originals)
    wipe(self.eventData)
    wipe(self.eventOriginals)
    wipe(self.updateData)
    tickRef[1] = 0
    callDepth = 0

    local wrapped = 0



    local missing = {}
    local typeCheck = type

    for _, path in ipairs(PROFILED_FUNCTIONS) do
        local container, key, original = ResolveFunctionPath(path)
        local resolved = container and type(original) == "function"
        if not resolved then missing[#missing + 1] = path end
        if resolved then

            self.originals[path] = { container = container, key = key, original = original }





            local dP  = { calls = 0, total = 0, selfMs = 0, descN = 0, max = 0, mem = 0 }
            local dR  = { calls = 0, total = 0, selfMs = 0, descN = 0, max = 0, mem = 0 }
            local dHP = { calls = 0, total = 0, selfMs = 0, descN = 0, max = 0, mem = 0 }
            local dHR = { calls = 0, total = 0, selfMs = 0, descN = 0, max = 0, mem = 0 }
            local dU  = { calls = 0, total = 0, selfMs = 0, descN = 0, max = 0, mem = 0 }

            self.data[path .. "|P"]  = dP
            self.data[path .. "|R"]  = dR
            self.data[path .. "|HP"] = dHP
            self.data[path .. "|HR"] = dHR
            self.data[path .. "|?"]  = dU



            local ts = { lastTick = -1, calls = 0, maxPerTick = 0 }
            self.tickStats[path] = ts

            local orig = original
            local tref = tickRef

            container[key] = function(selfArg, a1, ...)

                local cur = tref[1]
                if ts.lastTick ~= cur then
                    ts.lastTick = cur
                    ts.calls = 0
                end
                ts.calls = ts.calls + 1
                if ts.calls > ts.maxPerTick then
                    ts.maxPerTick = ts.calls
                end





                local d = callDepth + 1
                callDepth = d
                childMs[d] = 0
                childN[d] = 0





                local m0 = collectgarbage("count")
                local t0 = debugprofilestop()
                local r1, r2, r3, r4, r5 = orig(selfArg, a1, ...)
                local elapsed = debugprofilestop() - t0
                local mDelta = collectgarbage("count") - m0
                if mDelta < 0 then mDelta = 0 end



                local ct, cn = childMs[d], childN[d]
                callDepth = d - 1
                if d > 1 then
                    childMs[d - 1] = childMs[d - 1] + elapsed
                    childN[d - 1] = childN[d - 1] + cn + 1
                end
                local selfDelta = elapsed - ct
                if selfDelta < 0 then selfDelta = 0 end


                local bucket
                if typeCheck(a1) == "table" and a1.unit then
                    if a1.isPinnedFrame then
                        bucket = a1.isRaidFrame and dHR or dHP
                    else
                        bucket = a1.isRaidFrame and dR or dP
                    end
                else
                    bucket = dU
                end
                bucket.calls = bucket.calls + 1
                bucket.total = bucket.total + elapsed
                bucket.selfMs = bucket.selfMs + selfDelta
                bucket.descN = bucket.descN + cn
                bucket.mem = bucket.mem + mDelta
                if elapsed > bucket.max then bucket.max = elapsed end

                return r1, r2, r3, r4, r5
            end

            wrapped = wrapped + 1
        end
    end







    local eventData = self.eventData
    local eventsWrapped = 0
    for _, dispatcher in ipairs(PROFILED_EVENT_DISPATCHERS) do
        local container = dispatcher.container
        local key = dispatcher.key
        local original = container[key]
        if type(original) == "function" then
            self.eventOriginals[key] = { container = container, key = key, original = original }
            local orig = original
            local source = dispatcher.source

            container[key] = function(selfArg, event, ...)




                local d = callDepth + 1
                callDepth = d
                childMs[d] = 0
                childN[d] = 0

                local m0 = collectgarbage("count")
                local t0 = debugprofilestop()
                local r1, r2, r3, r4, r5 = orig(selfArg, event, ...)
                local elapsed = debugprofilestop() - t0
                local mDelta = collectgarbage("count") - m0
                if mDelta < 0 then mDelta = 0 end

                local ct, cn = childMs[d], childN[d]
                callDepth = d - 1
                if d > 1 then
                    childMs[d - 1] = childMs[d - 1] + elapsed
                    childN[d - 1] = childN[d - 1] + cn + 1
                end
                local selfDelta = elapsed - ct
                if selfDelta < 0 then selfDelta = 0 end

                local bucket = eventData[event]
                if not bucket then
                    bucket = { calls = 0, total = 0, selfMs = 0, descN = 0,
                               max = 0, mem = 0, source = source }
                    eventData[event] = bucket
                end
                bucket.calls = bucket.calls + 1
                bucket.total = bucket.total + elapsed
                bucket.selfMs = bucket.selfMs + selfDelta
                bucket.descN = bucket.descN + cn
                bucket.mem = bucket.mem + mDelta
                if elapsed > bucket.max then bucket.max = elapsed end

                return r1, r2, r3, r4, r5
            end
            eventsWrapped = eventsWrapped + 1
        end
    end













    local updatesWrapped = 0
    local toRemove
    for frame, handler in pairs(onUpdateRegistry) do
        if frame == tickFrame or frame == Profiler.frame then





        elseif not IsDFFrame(frame) then

            toRemove = toRemove or {}
            toRemove[#toRemove + 1] = frame
        else
            WrapFrameOnUpdate(frame, handler)
            updatesWrapped = updatesWrapped + 1
        end
    end
    if toRemove then
        for i = 1, #toRemove do
            onUpdateRegistry[toRemove[i]] = nil
        end
    end


    tickFrame:Show()

    DF:Say(format("Recording — %d/%d functions, %d events, %d OnUpdate handlers instrumented (wrapper overhead %sus/call, subtracted)",
        wrapped, #PROFILED_FUNCTIONS, eventsWrapped, updatesWrapped, FormatUs(self.overheadMs)))



    if #missing > 0 then
        DF:Say("Profiler targets that did NOT resolve (not measured)", tostring(#missing), "BAD")
        for _, path in ipairs(missing) do
            print("    " .. DF.OUT.BAD .. path .. "|r")
        end
    end
end

function Profiler:Stop()
    if not self.active then return end
    self.stopTime = debugprofilestop()
    self.active = false
    self.containerDelta = self:_ContainerStatsDelta()


    for _, entry in pairs(self.originals) do
        entry.container[entry.key] = entry.original
    end
    for _, entry in pairs(self.eventOriginals) do
        entry.container[entry.key] = entry.original
    end



    for frame, entry in pairs(onUpdateWrapped) do
        installingOnUpdate = true
        frame:SetScript("OnUpdate", entry.original)
        installingOnUpdate = false
    end
    wipe(onUpdateWrapped)




    tickFrame:Hide()
    callDepth = 0

    DF:Say("Profiler stopped", FormatElapsed(self:GetElapsedSeconds()), "NEUTRAL")
end

function Profiler:Reset()
    for _, d in pairs(self.data) do
        d.calls = 0
        d.total = 0
        d.selfMs = 0
        d.descN = 0
        d.max = 0
        d.mem = 0
    end
    for _, ts in pairs(self.tickStats) do
        ts.lastTick = -1
        ts.calls = 0
        ts.maxPerTick = 0
    end

    wipe(self.eventData)
    for _, d in pairs(self.updateData) do
        d.calls = 0
        d.total = 0
        d.selfMs = 0
        d.descN = 0
        d.max = 0
        d.mem = 0
    end
    callDepth = 0
    if self.active then
        self.startTime = debugprofilestop()
        self:_SnapshotContainerStats()
        self.containerDelta = nil
    end
end











function Profiler:_SnapshotContainerStats()
    local s = DF.AuraContainer and DF.AuraContainer.stats
    if s then
        self.containerStats0 = { builds = s.builds, teardowns = s.teardowns, defers = s.defers }
    else
        self.containerStats0 = nil
    end
end

function Profiler:_ContainerStatsDelta()
    local s = DF.AuraContainer and DF.AuraContainer.stats
    local s0 = self.containerStats0
    if not (s and s0) then return nil end
    return {
        builds    = s.builds - s0.builds,
        teardowns = s.teardowns - s0.teardowns,
        defers    = s.defers - s0.defers,
    }
end


function Profiler:GetContainerDelta()
    if self.active then return self:_ContainerStatsDelta() end
    return self.containerDelta
end

function Profiler:Toggle()
    if self.active then self:Stop() else self:Start() end
end

function Profiler:GetElapsedSeconds()
    if self.startTime == 0 then return 0 end
    local endTime = self.active and debugprofilestop() or self.stopTime
    return (endTime - self.startTime) / 1000
end

local function GetActiveSource(self)
    if self.viewMode == "events" then return self.eventData end
    if self.viewMode == "updates" then return self.updateData end
    return self.data
end

function Profiler:GetTotalCalls()
    local total = 0
    for _, d in pairs(GetActiveSource(self)) do total = total + d.calls end
    return total
end














local function ViewUsesSelf(mode)
    return mode == "functions"
end





function Profiler:GetGrandTotalMs()
    local _, grand = self:GetSortedResults()
    return grand or 0
end


local TYPE_LABELS = {
    ["|P"]  = "  [Party]",
    ["|R"]  = "  [Raid]",
    ["|HP"] = "  [HL-P]",
    ["|HR"] = "  [HL-R]",
    ["|?"]  = "",
}

function Profiler:GetSortedResults()
    if self.viewMode == "events" then
        return self:GetSortedEventResults()
    end
    if self.viewMode == "updates" then
        return self:GetSortedUpdateResults()
    end

    local results = {}
    local grandSelf = 0
    local tickStats = self.tickStats
    local oh = self.overheadMs




    local function CorrectedMax(m)
        local v = m - oh
        return v > 0 and v or 0
    end

    if self.splitByFrame then

        for key, d in pairs(self.data) do
            if d.calls > 0 then
                local total, selfMs = Corrected(d.total, d.selfMs, d.calls, d.descN)
                grandSelf = grandSelf + selfMs

                local baseName, suffix = key:match("^(.+)(|.+)$")
                if not baseName then
                    baseName = key
                    suffix = ""
                end
                local displayName = baseName .. (TYPE_LABELS[suffix] or suffix)
                local ts = tickStats[baseName]
                results[#results + 1] = {
                    name = displayName,
                    calls = d.calls,
                    total = total,
                    selfMs = selfMs,
                    avg = total / d.calls,
                    max = CorrectedMax(d.max),

                    mem = d.calls > 0 and (d.mem * 1024 / d.calls) or 0,


                    peak = ts and ts.maxPerTick or 0,
                }
            end
        end
    else





        local aggregated = {}
        local aggOrder = {}
        for key, d in pairs(self.data) do
            if d.calls > 0 then
                local baseName = key:match("^(.+)|") or key
                if not aggregated[baseName] then
                    aggregated[baseName] = { calls = 0, total = 0, selfMs = 0, descN = 0, max = 0, mem = 0 }
                    aggOrder[#aggOrder + 1] = baseName
                end
                local agg = aggregated[baseName]
                agg.calls = agg.calls + d.calls
                agg.total = agg.total + d.total
                agg.selfMs = agg.selfMs + d.selfMs
                agg.descN = agg.descN + d.descN
                agg.mem = agg.mem + d.mem
                if d.max > agg.max then agg.max = d.max end
            end
        end

        for _, baseName in ipairs(aggOrder) do
            local agg = aggregated[baseName]
            local total, selfMs = Corrected(agg.total, agg.selfMs, agg.calls, agg.descN)
            grandSelf = grandSelf + selfMs
            local ts = tickStats[baseName]
            results[#results + 1] = {
                name = baseName,
                calls = agg.calls,
                total = total,
                selfMs = selfMs,
                avg = total / agg.calls,
                max = CorrectedMax(agg.max),
                mem = agg.calls > 0 and (agg.mem * 1024 / agg.calls) or 0,
                peak = ts and ts.maxPerTick or 0,
            }
        end
    end



    for _, r in ipairs(results) do
        r.pct = grandSelf > 0 and (r.selfMs / grandSelf * 100) or 0
    end
    local grandTotal = grandSelf

    local col = self.sortColumn
    local desc = self.sortDesc
    sort(results, function(a, b)
        if col == "name" then
            if desc then return a.name > b.name else return a.name < b.name end
        end
        if desc then return a[col] > b[col] else return a[col] < b[col] end
    end)

    return results, grandTotal
end




function Profiler:GetSortedUpdateResults()
    local results = {}
    local grandTotal = 0

    local oh = self.overheadMs

    for label, d in pairs(self.updateData) do
        if d.calls > 0 then
            local total, selfMs = Corrected(d.total, d.selfMs, d.calls, d.descN)
            grandTotal = grandTotal + total

            local short = label
            if #label > 36 then
                local tail = label:match("([^%.]+)$")
                short = tail and ("…" .. tail) or label:sub(-36)
            end
            local mx = d.max - oh
            results[#results + 1] = {
                name = short,
                calls = d.calls,
                total = total,
                selfMs = selfMs,
                avg = total / d.calls,
                max = mx > 0 and mx or 0,
                mem = d.calls > 0 and (d.mem * 1024 / d.calls) or 0,
                peak = 0,
            }
        end
    end

    for _, r in ipairs(results) do
        r.pct = grandTotal > 0 and (r.total / grandTotal * 100) or 0
    end

    local col = self.sortColumn
    local desc = self.sortDesc
    sort(results, function(a, b)
        if col == "name" then
            if desc then return a.name > b.name else return a.name < b.name end
        end
        if desc then return a[col] > b[col] else return a[col] < b[col] end
    end)

    return results, grandTotal
end





function Profiler:GetSortedEventResults()
    local results = {}
    local grandTotal = 0

    local oh = self.overheadMs

    for eventName, d in pairs(self.eventData) do
        if d.calls > 0 then
            local total, selfMs = Corrected(d.total, d.selfMs, d.calls, d.descN)
            grandTotal = grandTotal + total
            local mx = d.max - oh
            results[#results + 1] = {
                name = eventName .. (d.source and ("  [" .. d.source .. "]") or ""),
                calls = d.calls,
                total = total,




                selfMs = selfMs,
                avg = total / d.calls,
                max = mx > 0 and mx or 0,
                mem = d.calls > 0 and (d.mem * 1024 / d.calls) or 0,
                peak = 0,
            }
        end
    end

    for _, r in ipairs(results) do
        r.pct = grandTotal > 0 and (r.total / grandTotal * 100) or 0
    end

    local col = self.sortColumn
    local desc = self.sortDesc
    sort(results, function(a, b)
        if col == "name" then
            if desc then return a.name > b.name else return a.name < b.name end
        end
        if desc then return a[col] > b[col] else return a[col] < b[col] end
    end)

    return results, grandTotal
end





function Profiler:QuickProfile(duration)
    duration = duration or 10
    if self.active then self:Stop() end

    self:Start()
    DF:Say("Profiler auto-stopping", duration .. "s", "NEUTRAL")

    C_Timer.After(duration, function()
        if self.active then
            self:Stop()
            self:PrintResults()
            if Profiler.frame and Profiler.frame:IsShown() and Profiler.UpdateUI then
                Profiler.UpdateUI()
            end
        end
    end)
end





function Profiler:PrintResults()
    local results, grandTotal = self:GetSortedResults()
    local elapsed = self:GetElapsedSeconds()
    local totalCalls = self:GetTotalCalls()

    if #results == 0 then
        DF:Say("No data collected.")
        return
    end

    print(" ")



    DF:Say(format("[%s] %s | %s calls | %sms %s CPU",
        self.viewMode, FormatElapsed(elapsed), CommaNumber(totalCalls), FormatMs(grandTotal),
        ViewUsesSelf(self.viewMode) and "self" or "inclusive"))
    local cd = self:GetContainerDelta()
    if cd then

        local warn = (cd.builds > 0) and "|cffffff88" or "|cff88ff88"
        print(format("  %sAura containers: %d built, %d torn down, %d rebuilds deferred to combat end|r",
            warn, cd.builds, cd.teardowns, cd.defers))
    end
    print("  " .. DF.OUT.NEUTRAL .. ("—"):rep(14) .. "|r")

    for i, r in ipairs(results) do
        local color
        if r.pct >= 25 then color = "|cffff6666"
        elseif r.pct >= 10 then color = "|cffffff88"
        else color = "|cff88ff88" end

        print(format("  %s%2d. %-36s|r  %s calls  %sms  %sms self  %sus avg  %sus max  pk %s  %sB  %s%5.1f%%|r",
            color, i, r.name,
            CommaNumber(r.calls),
            FormatMs(r.total),
            FormatMs(r.selfMs or 0),
            FormatUs(r.avg),
            FormatUs(r.max),
            FormatPeak(r.peak),
            FormatBytes(r.mem),
            color, r.pct
        ))
    end

    print("  " .. DF.OUT.NEUTRAL .. ("—"):rep(14) .. "|r")
    print(" ")
end








local function TopN(self, mode, n)
    local prev = self.viewMode
    self.viewMode = mode
    local results, grand = self:GetSortedResults()
    self.viewMode = prev
    local out = {}
    for i = 1, math.min(n, #results) do
        out[i] = results[i]
    end
    return out, grand
end

function Profiler:PrintSummary()
    local elapsed = self:GetElapsedSeconds()
    if elapsed <= 0 then
        DF:Say("No data collected.")
        return
    end




    local _,  funcGrand = TopN(self, "functions", 0)
    local _,  evtGrand  = TopN(self, "events", 0)
    local _,  updGrand  = TopN(self, "updates", 0)

    print(" ")
    print(format("|cff00ff00DF Profiler Summary:|r %s elapsed", FormatElapsed(elapsed)))
    print(format("  Functions: %sms SELF CPU across wrapped DF methods (nested calls counted once)", FormatMs(funcGrand)))
    print(format("  Events:    %sms inclusive CPU across event handlers", FormatMs(evtGrand)))
    print(format("  OnUpdate:  %sms inclusive CPU across every-frame handlers", FormatMs(updGrand)))
    print("  " .. DF.OUT.NEUTRAL .. ("—"):rep(14) .. "|r")

    local function dump(label, mode)
        local rows = TopN(self, mode, 5)
        if #rows == 0 then
            print(format("  |cffaaaaaaTop 5 %s:|r (none)", label))
            return
        end
        print(format("  |cffffd700Top 5 %s:|r", label))
        for i, r in ipairs(rows) do
            print(format("    %d. %-34s  %s calls  %sms  %sms self  %sus avg  %s%%",
                i, r.name,
                CommaNumber(r.calls),
                FormatMs(r.total),
                FormatMs(r.selfMs or 0),
                FormatUs(r.avg),
                format("%.1f", r.pct)))
        end
    end
    dump("Functions (by total ms)", "functions")
    dump("Events (by total ms)",    "events")
    dump("OnUpdate (by total ms)",  "updates")

    print("  " .. DF.OUT.NEUTRAL .. ("—"):rep(14) .. "|r")
    print(" ")
end







Profiler.CommaNumber   = CommaNumber
Profiler.FormatMs      = FormatMs
Profiler.FormatUs      = FormatUs
Profiler.FormatBytes   = FormatBytes
Profiler.FormatPeak    = FormatPeak
Profiler.FormatElapsed = FormatElapsed



local toggleStub
toggleStub = function(self)
    if DF.EnsureOptionsLoaded and not DF:EnsureOptionsLoaded() then return end
    if Profiler.ToggleUI == toggleStub then
        DF:Err("profiler window unavailable -- companion loaded without ProfilerUI")
        return
    end
    return Profiler:ToggleUI()
end
Profiler.ToggleUI = toggleStub
