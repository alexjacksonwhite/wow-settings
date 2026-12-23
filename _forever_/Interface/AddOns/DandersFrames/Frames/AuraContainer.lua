local addonName, DF = ...


































































local CreateFrame = CreateFrame
local pcall, ipairs, pairs, type = pcall, ipairs, pairs, type
local wipe = wipe
local select, GetBuildInfo = select, GetBuildInfo
local InCombatLockdown = InCombatLockdown
local C_Spell = C_Spell

local issecretvalue = issecretvalue or function() return false end

DF.AuraContainer = DF.AuraContainer or {}
local AuraContainer = DF.AuraContainer





AuraContainer.stats = AuraContainer.stats or { builds = 0, teardowns = 0, defers = 0 }

local DBG = "AURACONTAINER"





AuraContainer._ownTestPreview = true















local function testShapeFor(h)
    if AuraContainer._testMode then return true end
    return (h and h._previewFrame and AuraContainer._ownTestPreview) and true or false
end
AuraContainer._testShapeFor = testShapeFor



local groupMaxFor



local warnedCurve, warnedBorder = false, false





local warnedDispelBorder, warnedDispelText = false, false
local warnedRestyle, warnedRefresh = false, false
local warnedCreate = false


local warnedLayout, warnedTeardownAnim = false, false




local warnedInitFrame, warnedInitHook = false, false



local warnedFilterString = false



local warnedPandemicBorder, warnedPandemicRegion, warnedPandemicCover = false, false, false
local warnedPandemicAnim, warnedPandemicBorderAnim = false, false







local SAFE_OVERLAY_ANIM = {
    DF_PULSATE     = true,
    DF_DASH        = true,
    CORNERS_ONLY   = true,
    BLINK          = true,
    DF_ORBIT       = true,
    DF_PROC        = true,
    DF_FLASH       = true,
    DF_PIXEL       = true,











    MARCHING_ANTS  = true,
}


AuraContainer.SAFE_BORDER_ANIM = SAFE_OVERLAY_ANIM









local _supported






local function probeSupported()


    if not DF.IS_MODERN_ENGINE then return false end
    if not (AuraUtil and AuraUtil.IsValidFilterString) then return false end
    local ok, frame = pcall(CreateFrame, "AuraContainer", nil, UIParent, "CustomAuraContainerTemplate")
    if not ok or not frame then return false end
    local hasGroups = type(frame.AddAuraGroup) == "function"
    pcall(function() frame:Hide() end)
    return hasGroups
end

function AuraContainer.IsSupported()
    if _supported == nil then
        local ok, res = pcall(probeSupported)
        _supported = (ok and res) and true or false
        if DF:DebugActive(DBG) then
            DF:Debug(DBG, "IsSupported probe -> %s (toc=%s)", tostring(_supported), tostring(select(4, GetBuildInfo())))
        end
    end
    return _supported
end








function AuraContainer.HasSpellFilter() return AuraContainer.IsSupported() end
function AuraContainer.HasSort()        return AuraContainer.IsSupported() end






















function AuraContainer.HasPandemic()
    return AuraContainer.IsSupported()
        and C_UnitAuras ~= nil
        and type(C_UnitAuras.GetRefreshExtendedDuration) == "function"
        and type(C_UnitAuras.GetAuraBaseDuration) == "function"
end







function AuraContainer.AurasRestricted()
    local f = C_Secrets and C_Secrets.ShouldAurasBeSecret
    if not f then return InCombatLockdown() end
    local ok, secret = pcall(f)
    return (not ok) or secret == true
end


do
    local warm = CreateFrame("Frame")
    warm:RegisterEvent("PLAYER_LOGIN")
    warm:SetScript("OnEvent", function(self)
        AuraContainer.IsSupported()
        self:UnregisterAllEvents()
    end)
end

































local PROVIDER_EVENT = "AURA_DATA_PROVIDER_SWITCH"









local function setContainerProviderDeaf(c, deaf)
    if not c then return end

























    if c.SetEditModePreviewEnabled then
        pcall(c.SetEditModePreviewEnabled, c, not deaf)
    end












    if AuraContainer._providerDeafOK ~= nil then return end

    if not deaf then



        return
    end















    local why
    if not c.UnregisterEvent then
        AuraContainer._providerDeafOK, AuraContainer._providerDeafWhy =
            false, "UnregisterEvent missing on the container"
        DF:Debug(DBG, "provider deafening: UnregisterEvent missing (expected on this build)")
        return
    end
    local ok, err = pcall(c.UnregisterEvent, c, PROVIDER_EVENT)
    if not ok then
        AuraContainer._providerDeafOK = false
        AuraContainer._providerDeafWhy = "UnregisterEvent errored: " .. tostring(err)




        if DF:DebugActive(DBG) then
            DF:Debug(DBG, "provider deafening refused (EXPECTED, rebirth fallback owns"
                .. " Edit Mode): %s", tostring(err))
        end
        return
    end


    local okQ, stillRegistered = pcall(c.IsEventRegistered, c, PROVIDER_EVENT)
    if not okQ then
        AuraContainer._providerDeafOK, why = true, "accepted; IsEventRegistered unavailable (UNVERIFIED)"
    elseif stillRegistered then
        AuraContainer._providerDeafOK, why = false, "silently refused — still registered after UnregisterEvent"
    else
        AuraContainer._providerDeafOK, why = true, "confirmed deaf"
    end
    AuraContainer._providerDeafWhy = why



    if AuraContainer._providerDeafOK then
        if DF:DebugActive(DBG) then
            DF:DebugWarn(DBG, "provider deafening SUCCEEDED (%s) — the 68914 refusal no longer"
                .. " holds on this build. Re-check the Edit Mode rebirth fallback and the"
                .. " forbidden-aspect notes above; they describe a build that has changed.", why)
        end
    else
        if DF:DebugActive(DBG) then
            DF:DebugWarn(DBG, "provider deafening %s — containers are NOT deaf while we believe"
                .. " they are; Edit Mode may render live auras.", why)
        end
    end
end








































function AuraContainer._probeEditModeSource(c)
    if AuraContainer._editSourceOK ~= nil then return end
    if not c or not AuraContainer._testMode then return end

    if not c.SetUseEditModeSource then
        AuraContainer._editSourceOK = false
        AuraContainer._editSourceWhy = "SetUseEditModeSource not exposed on the container (private mixin)"
        DF:Debug(DBG, "per-container sample source: %s", AuraContainer._editSourceWhy)
        return
    end

    local ok, err = pcall(c.SetUseEditModeSource, c, true)
    if not ok then
        AuraContainer._editSourceOK = false
        AuraContainer._editSourceWhy = "refused: " .. tostring(err)
        if DF:DebugActive(DBG) then
            DF:DebugWarn(DBG, "per-container sample source refused: %s", tostring(err))
        end
        return
    end







    AuraContainer._editSourceOK = true
    AuraContainer._editSourceWhy = "accepted (UNCONFIRMED — no getter; verify rows fill without the global switch)"
    DF:Debug(DBG, "per-container sample source: %s", AuraContainer._editSourceWhy)
end























function AuraContainer._queueTestBounce()
    if AuraContainer._bouncePending then return end
    AuraContainer._bouncePending = true
    C_Timer.After(0, function()
        AuraContainer._bouncePending = nil
        if not AuraContainer._testMode then return end
        pcall(function()
            if C_UnitAuras.ResetAuraDataProvider then C_UnitAuras.ResetAuraDataProvider() end
        end)
        local ok = pcall(function() C_UnitAuras.SwitchAuraDataProvider() end)
        if not ok then pcall(function() C_UnitAuras.SwitchAuraDataProvider(false) end) end












        for h in pairs(AuraContainer._handles or {}) do
            if not h._destroyed and h._testFrame and h.backend and h.config
               and h.config.enabled ~= false and h.config.mode ~= "missing" then
                if h.backend.setEnabled then pcall(function() h.backend:setEnabled(true) end) end
                if h.backend.refresh then pcall(function() h.backend:refresh() end) end
            end
        end
    end)
end































local function bounceContainer(c)
    c:Hide(); c:Show()
end

local function reparseContainer(c)
    if not c then return end


    pcall(bounceContainer, c)
end


















local KICK_CHUNK = 10

function AuraContainer._kickLiveParse(reason)


    local handles, containers = {}, {}
    for h in pairs(AuraContainer._handles or {}) do
        if not h._destroyed and not h._testFrame and h.backend and h.backend.refresh then
            handles[#handles + 1] = h
        end
    end


    local seen
    for s in pairs(AuraContainer._slotHandles or {}) do
        local owner = s.owner
        local c = owner and owner.container
        if c and not (owner.frame and owner.frame.dfIsTestFrame) then
            seen = seen or {}
            if not seen[c] then
                seen[c] = true
                containers[#containers + 1] = c
            end
        end
    end
    local nh, ns = #handles, #containers
    local gen = (AuraContainer._kickGen or 0) + 1
    AuraContainer._kickGen = gen
    local t0 = DF.DebugActive and DF:DebugActive("PERF") and debugprofilestop() or nil
    local i, frames = 0, 0
    local function step()
        if AuraContainer._kickGen ~= gen then return end
        if AuraContainer._testMode then return end
        frames = frames + 1
        local budget = KICK_CHUNK
        while budget > 0 and i < nh + ns do
            i = i + 1
            if i <= nh then
                local h = handles[i]

                if not h._destroyed and h.backend and h.backend.refresh then
                    pcall(function() h.backend:refresh() end)
                end
            else
                reparseContainer(containers[i - nh])
            end
            budget = budget - 1
        end
        if i < nh + ns then
            C_Timer.After(0, step)
        else
            DF:Debug(DBG, "%s: re-parsed %d live handles, %d slot owners over %d frames",
                reason or "test exit", nh, ns, frames)
            if t0 then DF:Debug("PERF", "_kickLiveParse done %.1fms (%s: %d handles, %d slot owners, %d frames)", debugprofilestop() - t0, reason or "test exit", nh, ns, frames) end
        end
    end



    C_Timer.After(0, step)
end






















local SWEEP_INTERVAL = 30






local flowCounts, flowTotal = {}, 0
local flowFrame = CreateFrame("Frame")
local syncFlowWatch
flowFrame:SetScript("OnEvent", function(_, _, unit)


    if not DF:DebugActive(DBG) then syncFlowWatch() return end
    if unit then
        flowTotal = flowTotal + 1
        flowCounts[unit] = (flowCounts[unit] or 0) + 1
    end
end)
local flowArmed = false
function syncFlowWatch()
    local want = (DF.DebugActive and DF:DebugActive(DBG)) and true or false
    if want == flowArmed then return end
    flowArmed = want
    if want then flowFrame:RegisterEvent("UNIT_AURA")
    else flowFrame:UnregisterEvent("UNIT_AURA") end
end
local function flushFlowLog()
    if not flowArmed then return end


    local zeroed, n = {}, GetNumGroupMembers()
    if n and n > 0 then
        local prefix = IsInRaid() and "raid" or "party"
        for i = 1, n do
            local u = prefix .. i
            if not flowCounts[u] and #zeroed < 10 then zeroed[#zeroed + 1] = u end
        end
    end
    if DF:DebugActive(DBG) then
        DF:Debug(DBG, "auraflow %ds: events=%d units=%d zeroflow=%s",
            SWEEP_INTERVAL, flowTotal,
            (function() local c = 0; for _ in pairs(flowCounts) do c = c + 1 end; return c end)(),
            (#zeroed > 0) and table.concat(zeroed, ",") or "-")
    end
    wipe(flowCounts); flowTotal = 0
end

local function anyLiveContainers()
    if next(AuraContainer._handles or {}) then return true end
    return next(AuraContainer._slotHandles or {}) ~= nil
end























local poolWatch = setmetatable({}, { __mode = "k" })
local function samplePoolGrowth()
    if not (DF.DebugActive and DF:DebugActive(DBG)) then return end
    for h in pairs(AuraContainer._handles or {}) do
        local keys = not h._destroyed and not h._testFrame
            and h.backend and h.backend.groupKeys
        local c = keys and #keys > 0 and h.backend.container
        if c and c.GetAuraGroupFrameCount then
            local w = poolWatch[h]
            if not w then w = { base = {} }; poolWatch[h] = w end
            for i = 1, #keys do
                local key = keys[i]
                local ok, n = pcall(c.GetAuraGroupFrameCount, c, key)
                n = (ok and type(n) == "number") and n or 0
                local base = w.base[key]
                if base == nil then



                    w.base[key] = n
                elseif n > base then
                    w.base[key] = n
                    local unit = h.config and h.config.unit
                    DF:DebugWarn(DBG,
                        "POOL GREW unit=%s group=%s %d -> %d: more than %d auras were assigned to"
                        .. " this one group at once. Latched for the session — this line is proof"
                        .. " the overflow happened even if a kick has already healed the display.",
                        tostring(unit), tostring(key), base, n, base)
                end
            end
        end
    end
end






















local sentinelWarned = {}
local function auraCountOn(unit, filterStr)
    local ok, ids = pcall(C_UnitAuras.GetUnitAuraInstanceIDs, unit, filterStr)
    if not ok or type(ids) ~= "table" then return nil end
    local okN, n = pcall(function() return #ids end)
    if not okN or (issecretvalue and issecretvalue(n)) or type(n) ~= "number" then return nil end
    return n
end










local sentinelCursor = 0
local function nextGroupUnit()
    local n = (GetNumGroupMembers and GetNumGroupMembers()) or 0
    if n <= 1 then return nil end
    local raid = IsInRaid and IsInRaid()
    local count = raid and n or (n - 1)
    if count < 1 then return nil end
    sentinelCursor = (sentinelCursor % count) + 1
    return (raid and "raid" or "party") .. sentinelCursor
end





local function sentinelCtx(unit)
    local parts = { "exists=" .. (UnitExists(unit) and 1 or 0) }
    local oka, a = pcall(UnitCanAssist, "player", unit)
    local aSecret = issecretvalue and issecretvalue(a) or false
    parts[#parts + 1] = "assist=" .. ((oka and not aSecret) and (a and 1 or 0) or "?")
    local okv, v = pcall(UnitIsVisible, unit)
    local vSecret = issecretvalue and issecretvalue(v) or false
    parts[#parts + 1] = "vis=" .. ((okv and not vSecret) and (v and 1 or 0) or "?")
    return table.concat(parts, " ")
end






local function checkContradiction(unit, polarity)
    local str = polarity .. "|!" .. polarity
    local contra = auraCountOn(unit, str)
    if not contra or contra == 0 then return end
    local plain = auraCountOn(unit, polarity)
    local ctx = sentinelCtx(unit)



    local latch = "contra:" .. polarity .. "|" .. ctx
    if sentinelWarned[latch] then return end
    sentinelWarned[latch] = true
    if DF:DebugActive(DBG) then
        DF:DebugWarn(DBG,
            "PARK/POLARITY DRIFT on %s: %q matched %d (plain %s=%s) — %s [%s]. Parked slots"
            .. " are held dark by the enable bit; the string is a canary only.",
            tostring(unit), str, contra, polarity, tostring(plain),
            (plain and contra == plain) and "NEGATION IGNORED (equals plain)"
                or "contradiction resolved to something else",
            ctx)
    end
end

local function checkPartition(unit)
    local all    = auraCountOn(unit, "HELPFUL")
    local mine   = auraCountOn(unit, "HELPFUL|PLAYER")
    local others = auraCountOn(unit, "HELPFUL|!PLAYER")
    if not (all and mine and others) or (mine + others == all) then return end
    local ctx = sentinelCtx(unit)
    local latch = "partition|" .. ctx
    if sentinelWarned[latch] then return end
    sentinelWarned[latch] = true
    if DF:DebugActive(DBG) then
        DF:DebugWarn(DBG,
            "PLAYER-token partition broken on %s: HELPFUL=%d but PLAYER=%d + !PLAYER=%d [%s] —"
            .. " the '!' negation machinery has drifted; every negation-token dedup lattice"
            .. " (debuff row, debuff groups, othersOnly, dispel gap) is suspect.",
            tostring(unit), all, mine, others, ctx)
    end
end

local function checkParkSentinel()
    if not (DF.DebugActive and DF:DebugActive(DBG)) then return end
    if not (C_UnitAuras and C_UnitAuras.GetUnitAuraInstanceIDs) then return end


    local units = { "player" }
    local g = nextGroupUnit()
    if g and UnitExists(g) then units[#units + 1] = g end
    for i = 1, #units do
        local u = units[i]
        checkContradiction(u, "HELPFUL")
        checkContradiction(u, "HARMFUL")
        checkPartition(u)
    end
end





















local OOR_MIN_UNITS  = 2
local OOR_MIN_AURAS  = 3
local function checkOutOfRangeAttribution()
    if sentinelWarned.oorAttribution then return end


    if not (DF.DebugActive and DF:DebugActive(DBG)) then return end
    if not (C_UnitAuras and C_UnitAuras.GetUnitAuraInstanceIDs) then return end
    if not IsInGroup() then return end
    local prefix, count = "party", 4
    if IsInRaid() then prefix, count = "raid", math.min(MAX_RAID_MEMBERS or 40, 40) end
    local inN, inAll, inMine = 0, 0, 0
    local outN, outAll, outMine = 0, 0, 0
    for i = 1, count do
        local unit = prefix .. i
        if UnitExists(unit) and not DF.UnitIsUnit(unit, "player") and UnitIsConnected(unit) then













            local okR, inRange, checked = pcall(UnitInRange, unit)
            local secret = issecretvalue
                and (issecretvalue(inRange) or issecretvalue(checked)) or false
            if okR and not secret and checked then
                local all  = auraCountOn(unit, "HELPFUL")
                local mine = auraCountOn(unit, "HELPFUL|PLAYER")
                if all and mine and all > 0 then
                    if inRange then
                        inN, inAll, inMine = inN + 1, inAll + all, inMine + mine
                    else
                        outN, outAll, outMine = outN + 1, outAll + all, outMine + mine
                    end
                end
            end
        end
    end
    if inN < OOR_MIN_UNITS or outN < OOR_MIN_UNITS then return end
    if inAll < OOR_MIN_AURAS or outAll < OOR_MIN_AURAS then return end
    local inRatio, outRatio = inMine / inAll, outMine / outAll



    if outRatio >= 0.95 and inRatio <= 0.60 then
        sentinelWarned.oorAttribution = true
        DF:DebugWarn(DBG,
            "PLAYER token looks OPEN AT DISTANCE: out-of-range units report %d/%d helpful"
            .. " auras as yours (%.2f) while in-range units report %d/%d (%.2f) in the same"
            .. " tick. Same filter strings, same moment — distance is the only variable, so"
            .. " \"Only Mine\" is likely admitting other casters' auras on far units."
            .. " (If both halves were high this would be silent: that is the control.)",
            outMine, outAll, outRatio, inMine, inAll, inRatio)
    end
end


















function AuraContainer.NoteRangeTransition(unit, inRange)
    if not (DF.DebugActive and DF:DebugActive("RANGE")) then return end
    if type(unit) ~= "string" or not (C_UnitAuras and C_UnitAuras.GetUnitAuraInstanceIDs) then return end
    if issecretvalue and issecretvalue(inRange) then return end
    local all  = auraCountOn(unit, "HELPFUL")
    local mine = auraCountOn(unit, "HELPFUL|PLAYER")
    if not (all and mine) then return end
    DF:Debug("RANGE", "aura snapshot %s unit=%s helpful=%d ofWhichMine=%d%s",
        inRange and "IN " or "OUT", tostring(unit), all, mine,
        (all > 0 and mine == all) and "  <-- claims ALL of them" or "")
end







local SLOT_ACCUM_WARN = 24
local accumWarned = setmetatable({}, { __mode = "k" })
local function checkSlotAccumulation()
    if not (DF.DebugActive and DF:DebugActive(DBG)) then return end
    local byOwner
    for h in pairs(AuraContainer._slotHandles or {}) do
        local ow = h.owner
        if ow and not accumWarned[ow] then
            byOwner = byOwner or {}
            byOwner[ow] = (byOwner[ow] or 0) + 1
        end
    end
    if not byOwner then return end
    for ow, n in pairs(byOwner) do
        if n >= SLOT_ACCUM_WARN then
            accumWarned[ow] = true
            DF:DebugWarn(DBG,
                "slot accumulation: owner %s holds %d slots — structural-edit minting"
                .. " (one permanent button per Frame Level / animation slider value)."
                .. " Harmless, permanent until /reload; the /df debug idgate slot audit"
                .. " has the breakdown.", tostring(ow.unit), n)
        end
    end
end
























local function unitVisLatched(unit)
    local reg = AuraContainer._invisibleUnits
    return (unit and reg and reg[unit]) and true or nil
end

local function handleVisDark(h)
    if not h or not h._idGateSourceRelative then return false end


    if h.config and h.config.parentDrivenVisibility then return false end
    return unitVisLatched(h.config and h.config.unit) and true or false
end

local function slotVisDark(s)
    if not s or not s._idGateSourceRelative then return false end
    return unitVisLatched(s.owner and s.owner.unit) and true or false
end
AuraContainer._handleVisDark = handleVisDark
AuraContainer._slotVisDark   = slotVisDark






















local darkWarned = {}


local groupDriftWarned = setmetatable({}, { __mode = "k" })
local function checkDarkMismatch()
    for h in pairs(AuraContainer._slotHandles or {}) do
        local c = h.owner and h.owner.container
        if c and c.IsAuraSlotEnabled then
            local dark = (h.parked or h._deathLatched or slotVisDark(h)) and true or false
            local okRead, isEnabled = pcall(c.IsAuraSlotEnabled, c, h.key)
            local secretEn = issecretvalue and issecretvalue(isEnabled) or false
            if okRead and not secretEn and isEnabled == dark then
                if not darkWarned[h.key] then
                    darkWarned[h.key] = true
                    if DF:DebugActive(DBG) then
                        DF:DebugWarn(DBG,
                            "SLOT ENABLE DRIFT: slot %s on %s — believed %s (parked=%s death=%s"
                            .. " vis=%s) but the engine slot is %s (pushOK=%s%s). Re-pushing.",
                            tostring(h.key), tostring(h.owner and h.owner.unit),
                            dark and "DARK" or "LIVE",
                            tostring(h.parked and true or false),
                            tostring(h._deathLatched and true or false),
                            tostring(slotVisDark(h)),
                            isEnabled and "ENABLED" or "DISABLED",
                            tostring(h._pushOK),
                            h._pendingTuning and ", replay queued" or "")
                    end
                end
                pcall(h._pushFilter, h)
            end
        end
    end








    for h in pairs(AuraContainer._handles or {}) do
        if not h._destroyed and h.container and h.container.IsAuraGroupEnabled and h.groupKeys then

            local dark = (h._deathLatched or handleVisDark(h)) and true or false
            for _, key in ipairs(h.groupKeys) do
                local okRead, isEnabled = pcall(h.container.IsAuraGroupEnabled, h.container, key)
                local secretEn = issecretvalue and issecretvalue(isEnabled) or false
                if okRead and not secretEn and isEnabled == dark then
                    if not groupDriftWarned[h] then
                        groupDriftWarned[h] = true
                        if DF:DebugActive(DBG) then
                            DF:DebugWarn(DBG,
                                "GROUP ENABLE DRIFT: %s on %s — believed %s (death=%s vis=%s)"
                                .. " but the engine group is %s. Re-pushing.",
                                tostring(key), tostring(h.config and h.config.unit),
                                dark and "DARK" or "LIVE",
                                tostring(h._deathLatched and true or false),
                                tostring(handleVisDark(h)),
                                isEnabled and "ENABLED" or "DISABLED")
                        end
                    end
                    pcall(h._pushEngineDark, h)
                    break
                end
            end
        end
    end
end

C_Timer.NewTicker(SWEEP_INTERVAL, function()
    syncFlowWatch()
    samplePoolGrowth()
    flushFlowLog()
    if AuraContainer._testMode then return end


    if InCombatLockdown() then return end
    checkParkSentinel()









    if DF.Pandemic and DF.Pandemic.SampleUnits then
        local g = nextGroupUnit()
        DF.Pandemic:SampleUnits("player", g)
    end
    checkOutOfRangeAttribution()
    checkSlotAccumulation()
    checkDarkMismatch()










    AuraContainer.ReconcileLatches("safety sweep")
    if not anyLiveContainers() then return end
    AuraContainer._kickLiveParse("safety sweep")
end)

local regenFrame = CreateFrame("Frame")
regenFrame:RegisterEvent("PLAYER_REGEN_ENABLED")










regenFrame:RegisterEvent("PLAYER_ENTERING_WORLD")
regenFrame:SetScript("OnEvent", function(_, event)
    local delay = (event == "PLAYER_ENTERING_WORLD") and 8 or 2




    C_Timer.After(delay, function()
        if InCombatLockdown() or AuraContainer._testMode then return end



        AuraContainer.ReconcileLatches(event == "PLAYER_ENTERING_WORLD"
            and "zone-in" or "post-combat")
        if not anyLiveContainers() then return end
        AuraContainer._kickLiveParse(event == "PLAYER_ENTERING_WORLD"
            and "zone-in heal" or "post-combat heal")
    end)
end)








local function skipNested(h)
    return h and h.config and h.config.parentDrivenVisibility
end

function AuraContainer.SetTestMode(on)
    on = on and true or false
    if (AuraContainer._testMode or false) == on then return end
    AuraContainer._testMode = on
    if DF:DebugActive(DBG) then
        DF:Debug(DBG, "SetTestMode -> %s", tostring(on))
    end









































    local function rebuildAll()


        local t0 = DF.DebugActive and DF:DebugActive("PERF") and debugprofilestop() or nil
        local n = 0
        if AuraContainer._handles then
            for h in pairs(AuraContainer._handles) do
                if not h._destroyed and h._testFrame and not skipNested(h) then
                    pcall(function() h:OnTestModeChanged() end)
                    n = n + 1
                end
            end
        end
        if t0 then DF:Debug("PERF", "SetTestMode(%s) rebuildAll %.1fms (%d test handles)", tostring(on), debugprofilestop() - t0, n) end
    end

    if on then
        AuraContainer._ownsProviderSwitch = true
        rebuildAll()



        if not AuraContainer._ownTestPreview then
            AuraContainer._queueTestBounce()
        end


    else
        AuraContainer._stopTestTicker()





        pcall(function()
            if C_UnitAuras.ResetAuraDataProvider then C_UnitAuras.ResetAuraDataProvider()
            else C_UnitAuras.SwitchAuraDataProvider(true) end
        end)
        AuraContainer._ownsProviderSwitch = false




        AuraContainer._kickLiveParse()
        rebuildAll()
    end
end









local function readColor(c, dr, dg, db, da)
    if type(c) ~= "table" then return dr or 1, dg or 1, db or 1, da or 1 end
    return c[1] or c.r or dr or 1, c[2] or c.g or dg or 1, c[3] or c.b or db or 1, c[4] or c.a or da or 1
end
























local filterCanonCache = {}
local function canonicalFilter(s)
    if type(s) ~= "string" or s == "" then return s end
    local hit = filterCanonCache[s]
    if hit ~= nil then return hit end
    local toks, seen = {}, {}
    for tok in s:gmatch("[^|%s]+") do
        if not seen[tok] then seen[tok] = true; toks[#toks + 1] = tok end
    end
    table.sort(toks, function(a, b)
        local an, bn = a:byte(1) == 33, b:byte(1) == 33
        local ab = an and a:sub(2) or a
        local bb = bn and b:sub(2) or b
        if ab ~= bb then return ab < bb end
        return (not an) and bn
    end)
    local out = table.concat(toks, "|")
    filterCanonCache[s] = out
    return out
end

local function normalizeFilters(filter)
    local out = {}
    if type(filter) == "string" then
        out[1] = { f = canonicalFilter(filter) }
    elseif type(filter) == "table" then
        for _, f in ipairs(filter) do
            if type(f) == "string" then
                out[#out + 1] = { f = canonicalFilter(f) }
            elseif type(f) == "table" and type(f.filter) == "string" then








                out[#out + 1] = { f = canonicalFilter(f.filter), key = f.key, candidateFilters = f.candidateFilters,
                                  onInit = f.onInit, style = f.style, noVisLatch = f.noVisLatch }
            end
        end
    end
    if #out == 0 then out[1] = { f = "HELPFUL" } end
    return out
end


local function resolveEnum(enumTable, name)
    if enumTable and type(name) == "string" and name ~= "" and enumTable[name] ~= nil then
        return enumTable[name]
    end
    return nil
end








local function deriveSort(config)
    local sortMethod, sortDirection
    if config.sort and type(config.sort.method) == "string" and _G.AuraContainerSortMethod then
        sortMethod = _G.AuraContainerSortMethod[config.sort.method]
        if sortMethod ~= nil and _G.AuraContainerSortDirection then
            sortDirection = _G.AuraContainerSortDirection[config.sort.direction or "Normal"]
        end
    end
    return sortMethod, sortDirection
end















































local HELPER_GATE_DEAD_CF = { maxDuration = 0 }
local helperGateDark = false












































local helperExcludedRoles = nil










local function helperUnitRole(unit)

    if DF.UnitIsUnit(unit, "player") and GetSpecializationRole and not DF.IS_FOREVER then
        local spec = C_SpecializationInfo.GetSpecialization()
        local role = spec and GetSpecializationRole(spec)
        if role and role ~= "NONE" then return role end
    end
    return DF.GetUnitRole and DF:GetUnitRole(unit)
end











local helperAllowedPlayers = nil

local function helperRoleExcluded(unit)
    if not (helperExcludedRoles and unit) then return false end
    local role = helperUnitRole(unit)
    if not role or role == "NONE" then return false end
    return helperExcludedRoles[role] == true
end








local function helperPlayerExcluded(unit)
    if not (helperAllowedPlayers and unit) then return false end
    local name, realm = UnitName(unit)
    if not name or name == "" then return false end
    if realm == "" then realm = nil end
    return not helperAllowedPlayers[name .. "-" .. (realm or GetRealmName())]
end



local function helperUnitExcluded(unit)
    return helperRoleExcluded(unit) or helperPlayerExcluded(unit)
end




function AuraContainer.IsHelperUnitExcluded(unit) return helperUnitExcluded(unit) end














































local function filterHasPlayerToken(f)
    if type(f) ~= "string" then return false end
    for component in f:gmatch("[^|]+") do
        if component == "PLAYER" then return true end
    end
    return false
end








local function applyCasterLock(filterString, cf)
    if not filterHasPlayerToken(filterString) then return cf end






    if cf and cf.isFromPlayerOrPlayerPet ~= nil then return cf end





    local out = {}
    if cf then for k, v in pairs(cf) do out[k] = v end end
    out.isFromPlayerOrPlayerPet = true
    return out
end


local function recordCandidateFilters(rec, config)





    if config.dfGate and (helperGateDark or helperUnitExcluded(config.unit)) then
        return HELPER_GATE_DEAD_CF
    end
    return applyCasterLock(rec.f, rec.candidateFilters or config.candidateFilters)
end













local function filterSourceRelative(filterString, _cf)
    if type(filterString) == "string" then
        for token in filterString:gmatch("[^|%s]+") do
            if (token:gsub("^!", "")) == "PLAYER" then return true end
        end
    end
    return false
end




local DYN_EVENT = {
    target    = "PLAYER_TARGET_CHANGED",
    focus     = "PLAYER_FOCUS_CHANGED",
    mouseover = "UPDATE_MOUSEOVER_UNIT",
}
local function dynPrefixOf(unit)
    if type(unit) ~= "string" then return nil end
    for prefix in pairs(DYN_EVENT) do
        if unit:sub(1, #prefix) == prefix then return prefix end
    end
    return nil
end










local function makeHolder(button, levelOffset)
    local h = CreateFrame("Frame", nil, button)
    h:SetAllPoints(button)
    h:SetFrameLevel(math.max(0, button:GetFrameLevel() + (levelOffset or 0)))
    return h
end







































DF.AuraButtonLevels = {
    PANDEMIC_TINT   = 2,
    BORDER          = 3,
    DISPEL_RING     = 4,
    DURATION        = 5,
    DISPEL_SYMBOL   = 5,
    STACK           = 6,
    PANDEMIC_BORDER = 7,
}
local LEVELS = DF.AuraButtonLevels







local function styleBarShared(slot, sb, barSpec, dr, dg, db2, da)
    if barSpec.texture and DF.SafeSetStatusBarTexture then
        DF:SafeSetStatusBarTexture(sb, barSpec.texture)
    end
    if barSpec.fill and barSpec.orientation and sb.SetOrientation then
        sb:SetOrientation(barSpec.orientation)




        DF:ApplyBarFillOrientation(sb, barSpec.orientation == "VERTICAL")
    end
    if sb.SetReverseFill then sb:SetReverseFill(barSpec.reverseFill and true or false) end

    if barSpec.bgColor or barSpec.bgTexture then
        if not slot.dfBarBG then
            slot.dfBarBG = sb:CreateTexture(nil, "BACKGROUND")
            slot.dfBarBG:SetAllPoints(sb)
        end
        local cr, cg, cb, ca = readColor(barSpec.bgColor, 0.15, 0.15, 0.15, 0.8)
        if barSpec.bgTexture then

            slot.dfBarBG:SetTexture(barSpec.bgTexture)
            slot.dfBarBG:SetVertexColor(cr, cg, cb, ca)
        else



            slot.dfBarBG:SetColorTexture(cr, cg, cb, ca)
        end
    elseif slot.dfBarBG then
        slot.dfBarBG:SetColorTexture(0, 0, 0, 0)
    end





    if barSpec.curve then
        sb:SetStatusBarColor(1, 1, 1, 1)
    else
        sb:SetStatusBarColor(readColor(barSpec.color, dr, dg, db2, da))
    end
end















local function styleButton_regions(slot, config)
    local style = config.style or {}





















    local host = slot.dfLevelHost or slot


    local isRow = config.mode ~= "overlay"
    local sx = config.layout and (config.layout.sizeX or config.layout.size) or 32
    local sy = config.layout and (config.layout.sizeY or config.layout.size) or sx
    if isRow then slot:SetSize(sx, sy) end







    local tt = style.tooltip
    if tt and slot.SetTooltipAnchorPoint and slot.SetHideTooltipInCombat then
        slot:SetTooltipAnchorPoint(tt.point, tt.x, tt.y)
        slot:SetHideTooltipInCombat(tt.hideInCombat == true)
    end



    if config.mode == "overlay" then
        local ov = style.overlay








        local subLvl = ov and ov.sublevel
        if ov and ov.tintColor then
            if not slot.dfTint then
                slot.dfTint = host:CreateTexture(nil, "OVERLAY")
                slot.dfTint:SetAllPoints(host)
            end
            if subLvl then slot.dfTint:SetDrawLayer("OVERLAY", subLvl) end
            slot.dfTint:SetColorTexture(readColor(ov.tintColor))
        end
















        if ov and ov.tintPandemicColor then
            if not slot.dfTintPandemic then
                slot.dfTintPandemic = host:CreateTexture(nil, "OVERLAY")
                slot.dfTintPandemic:SetAllPoints(host)
            end
            slot.dfTintPandemic:SetDrawLayer("OVERLAY", math.min((subLvl or 0) + 1, 7))








            local pr, pg, pb = readColor(ov.tintPandemicColor)
            local _, _, _, blend = readColor(ov.tintColor)
            slot.dfTintPandemic:SetColorTexture(pr, pg, pb)
            slot.dfTintPandemic:SetAlpha(blend or 1)
        end




























        local hf = ov and ov.healthFill
        if hf and hf.clampTo then
            if not slot.dfHealthFill then
                slot.dfHealthFill = host:CreateTexture(nil, "OVERLAY")
            end
            local t = slot.dfHealthFill
            if subLvl then t:SetDrawLayer("OVERLAY", subLvl) end
            t:ClearAllPoints()
            t:SetAllPoints(hf.clampTo)
            local fr, fg, fb = readColor(hf.color)
            if hf.texture then
                DF:SafeSetTexture(t, hf.texture)
                t:SetVertexColor(fr, fg, fb)
            else
                t:SetColorTexture(fr, fg, fb)
            end
            t:SetAlpha(hf.alpha or 1)


            if hf.pandemicColor then
                if not slot.dfHealthFillPandemic then
                    slot.dfHealthFillPandemic = host:CreateTexture(nil, "OVERLAY")
                end
                local pt = slot.dfHealthFillPandemic
                pt:SetDrawLayer("OVERLAY", math.min((subLvl or 0) + 1, 7))
                pt:ClearAllPoints()
                pt:SetAllPoints(hf.clampTo)
                local pr, pg, pb = readColor(hf.pandemicColor)
                if hf.texture then
                    DF:SafeSetTexture(pt, hf.texture)
                    pt:SetVertexColor(pr, pg, pb)
                else
                    pt:SetColorTexture(pr, pg, pb)
                end
                pt:SetAlpha(hf.alpha or 1)
            end
        end








        local mh = ov and ov.mirrorHost
        if mh then
            if not slot.dfMirrorHost then
                slot.dfMirrorHost = CreateFrame("Frame", nil, host)
                slot.dfMirrorHost:SetAllPoints(host)
                slot.dfMirrorHost:EnableMouse(false)
            end
            if type(mh.onHost) == "function" then mh.onHost(slot.dfMirrorHost) end
        end
    else










        local squareSpec = style.square
        if squareSpec then
            if squareSpec.show == false then


                if slot.dfSquare then slot.dfSquare:Hide() end
            else
                if not slot.dfSquare then
                    slot.dfSquare = host:CreateTexture(nil, "BACKGROUND")
                end
                local inset = squareSpec.inset or 0
                slot.dfSquare:ClearAllPoints()
                slot.dfSquare:SetPoint("TOPLEFT", inset, -inset)
                slot.dfSquare:SetPoint("BOTTOMRIGHT", -inset, inset)
                slot.dfSquare:SetColorTexture(readColor(squareSpec.color))
                slot.dfSquare:Show()
            end
        end
        local iconSpec = style.icon
        if not squareSpec and (iconSpec == nil or iconSpec.show ~= false) then
            if not slot.dfIcon then
                slot.dfIcon = host:CreateTexture(nil, "BACKGROUND")
            end


            local inset = (iconSpec and iconSpec.inset) or 1
            slot.dfIcon:ClearAllPoints()
            slot.dfIcon:SetPoint("TOPLEFT", inset, -inset)
            slot.dfIcon:SetPoint("BOTTOMRIGHT", -inset, inset)
            local staticID = iconSpec and iconSpec.staticSpellID
            if staticID and C_Spell and C_Spell.GetSpellTexture then
                local tex = C_Spell.GetSpellTexture(staticID)
                if tex then slot.dfIcon:SetTexture(tex) end
            end
            local zoom = not (iconSpec and iconSpec.zoom == false)
            slot.dfIcon:SetTexCoord(zoom and 0.08 or 0, zoom and 0.92 or 1, zoom and 0.08 or 0, zoom and 0.92 or 1)
        end
    end







    local borderSpec = style.border
    if borderSpec and DF.Border then
        if not slot.dfBorder then




            local ok, w = pcall(function()
                return DF.Border:New(host, {
                    solidOnly = true,
                    secretRect = true,
                    frameLevelOffset = LEVELS.BORDER,
                })
            end)
            if ok then slot.dfBorder = w end
        end
        if slot.dfBorder then
            local ok, err = pcall(function()
                local spec = borderSpec.spec
                if not spec and borderSpec.db and borderSpec.prefix then
                    local iconMode = borderSpec.iconMode
                    if iconMode == nil then iconMode = (config.mode ~= "overlay") end
                    spec = DF.Border:BuildSpec(borderSpec.db, borderSpec.prefix, { unit = config.unit, frame = slot, iconMode = iconMode })



                    if spec then spec.knownWidth, spec.knownHeight = sx, sy end
                end





























                if spec then
                    local animType = spec.animation and spec.animation.type
                    if not config.adBorderAnim
                        or not (animType and SAFE_OVERLAY_ANIM[animType]) then
                        spec.animation = nil
                    end










                    if spec.animation and isRow then
                        spec.animation.procStart = true
                    end





                    if spec.renderScale == nil then
                        spec.renderScale = tonumber(config.layout and config.layout.scale) or 1
                    end
                    DF.Border:Apply(slot.dfBorder, spec)
                end
            end)




















            slot._dfBorderPandemicWanted = (borderSpec.pandemicSpec and DF.Border) and true or false
            if borderSpec.pandemicSpec and DF.Border then
                if not slot.dfBorderPandemicHolder then
                    slot.dfBorderPandemicHolder = makeHolder(host, LEVELS.PANDEMIC_BORDER)
                    slot.dfBorderPandemicHolder:Hide()
                    local okP, wP = pcall(function()
                        return DF.Border:New(slot.dfBorderPandemicHolder, {
                            solidOnly = true, secretRect = true, frameLevelOffset = 0,
                        })
                    end)
                    if okP then slot.dfBorderPandemic = wP end
                end
                if slot.dfBorderPandemic then
                    local okA, errA = pcall(function()
                        local pspec = borderSpec.pandemicSpec

















                        local pAnimType = pspec.animation and pspec.animation.type
                        if not config.adBorderAnim
                            or not (pAnimType and SAFE_OVERLAY_ANIM[pAnimType]) then
                            pspec.animation = nil
                        end
                        if pspec.renderScale == nil then
                            pspec.renderScale = tonumber(config.layout and config.layout.scale) or 1
                        end
                        pspec.knownWidth, pspec.knownHeight = sx, sy
                        DF.Border:Apply(slot.dfBorderPandemic, pspec)
                    end)
                    if not okA and not warnedBorder then
                        warnedBorder = true
                        if DF:DebugActive(DBG) then
                            DF:DebugWarn(DBG, "pandemic border apply failed: %s", tostring(errA))
                        end
                    end














                    if not slot.AddPandemicRegion then slot.dfBorderPandemicHolder:Show() end
                end
            end
            if not ok and not warnedBorder then
                warnedBorder = true
                if DF:DebugActive(DBG) then
                    DF:DebugWarn(DBG, "DF.Border on aura button failed (taint?): %s", tostring(err))
                end
            end
        end
    end


    local cdSpec = style.cooldown
    if isRow and (cdSpec == nil or cdSpec.show ~= false) then
        if not slot.dfCD then
            slot.dfCD = CreateFrame("Cooldown", nil, host, "CooldownFrameTemplate")
        end
        slot.dfCD:SetAllPoints(slot.dfIcon or slot.dfSquare or host)

        local wantSwipe = (cdSpec == nil or cdSpec.swipe ~= false)










        local cdEdge, cdBling = cdSpec and cdSpec.edge, cdSpec and cdSpec.bling
        local wantEdge, wantBling
        if cdEdge == nil then wantEdge = wantSwipe else wantEdge = (cdEdge ~= false) end
        if cdBling == nil then wantBling = wantSwipe else wantBling = (cdBling ~= false) end

        if slot.dfCD.SetDrawSwipe then slot.dfCD:SetDrawSwipe(wantSwipe) end
        if slot.dfCD.SetDrawEdge then slot.dfCD:SetDrawEdge(wantEdge) end
        if slot.dfCD.SetDrawBling then slot.dfCD:SetDrawBling(wantBling) end
        if slot.dfCD.SetReverse then slot.dfCD:SetReverse(cdSpec ~= nil and cdSpec.reverse == true) end
        if slot.dfCD.SetHideCountdownNumbers then
            slot.dfCD:SetHideCountdownNumbers(not (cdSpec and cdSpec.numbers))
        end
    end




    local durSpec = style.duration
    if isRow and durSpec and durSpec.show then
        if not slot.dfDur then


            slot.dfDurHolder = makeHolder(host, durSpec.level or LEVELS.DURATION)
            slot.dfDur = slot.dfDurHolder:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
        end
        DF.TextStyle:Apply(slot.dfDur, durSpec, slot.dfDurHolder)
    end


    local stackSpec = style.stacks
    if isRow and stackSpec and stackSpec.show then
        if not slot.dfStack then




            slot.dfStackHolder = makeHolder(host, stackSpec.level or LEVELS.STACK)
            slot.dfStack = slot.dfStackHolder:CreateFontString(nil, "OVERLAY", "NumberFontNormal")
        end
        DF.TextStyle:Apply(slot.dfStack, stackSpec, slot.dfStackHolder)
    end












    local barSpec = style.bar
    if isRow and barSpec and barSpec.show then
        if not slot.dfBar then
            slot.dfBar = CreateFrame("StatusBar", nil, host)
            slot.dfBar:SetStatusBarTexture("Interface\\TargetingFrame\\UI-StatusBar")
            slot.dfBar:SetMinMaxValues(0, 1)
        end
        local sb = slot.dfBar
        if barSpec.fill then

            sb:ClearAllPoints()
            sb:SetAllPoints(host)
        else




            local gap = tonumber(barSpec.gap) or 2
            sb:ClearAllPoints()
            if barSpec.position == "TOP" then
                sb:SetPoint("BOTTOMLEFT", host, "TOPLEFT", 0, gap)
                sb:SetPoint("BOTTOMRIGHT", host, "TOPRIGHT", 0, gap)
            else
                sb:SetPoint("TOPLEFT", host, "BOTTOMLEFT", 0, -gap)
                sb:SetPoint("TOPRIGHT", host, "BOTTOMRIGHT", 0, -gap)
            end
            sb:SetHeight(barSpec.height or 4)
        end

        if barSpec.fill then
            styleBarShared(slot, sb, barSpec, 1, 1, 1, 1)
        else
            styleBarShared(slot, sb, barSpec, 0.2, 0.9, 0.3, 1)
        end
    end


    local nameSpec = style.spellName
    if isRow and nameSpec and nameSpec.show then
        if not slot.dfName then


            slot.dfNameHolder = makeHolder(host, LEVELS.DURATION)
            slot.dfName = slot.dfNameHolder:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
        end
        slot.dfName:ClearAllPoints()
        slot.dfName:SetPoint(nameSpec.anchor or "TOP", slot.dfNameHolder, nameSpec.anchor or "TOP", nameSpec.offsetX or 0, nameSpec.offsetY or 16)
        if DF.SafeSetFont then DF:SafeSetFont(slot.dfName, nameSpec.font, nameSpec.size or 10, nameSpec.outline or "NONE") end
    end










    local casterSpec = style.casterName
    if isRow and casterSpec and casterSpec.show then
        if not slot.dfCaster then


            slot.dfCasterHolder = makeHolder(host, LEVELS.DURATION)
            slot.dfCaster = slot.dfCasterHolder:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
        end
        DF.TextStyle:Apply(slot.dfCaster, casterSpec, slot.dfCasterHolder)
    end


    local dispelSpec = style.dispel
    if dispelSpec then
        if dispelSpec.nativeBorder and not slot.dfAuraBorder then





            slot.dfDispelHolder = makeHolder(host, dispelSpec.level or LEVELS.DISPEL_RING)








            slot.dfDispelHolder:SetAlpha(0)
            slot.dfAuraBorder = slot.dfDispelHolder:CreateTexture(nil, "OVERLAY")





            slot.dfAuraBorder:SetTexture("Interface\\AddOns\\DandersFrames\\Media\\DF_SquareRing")
        end
        if slot.dfAuraBorder then


            local ins = dispelSpec.inset or -2
            slot.dfAuraBorder:ClearAllPoints()
            slot.dfAuraBorder:SetPoint("TOPLEFT", slot.dfDispelHolder, "TOPLEFT", ins, -ins)
            slot.dfAuraBorder:SetPoint("BOTTOMRIGHT", slot.dfDispelHolder, "BOTTOMRIGHT", -ins, ins)








            local t = dispelSpec.thickness or 2
            local function ringCrop(sEff)
                if sEff <= 0 or 4 * t >= sEff then return 0 end
                local a = (sEff - 4 * t) / (4 * (sEff - 2 * t))
                if a < 0 then a = 0 elseif a > 0.2495 then a = 0.2495 end
                return a
            end
            local aX = ringCrop(sx - 2 * ins)
            local aY = ringCrop(sy - 2 * ins)
            slot.dfAuraBorder:SetTexCoord(aX, 1 - aX, aY, 1 - aY)
        end
        if dispelSpec.nativeSymbol and not slot.dfSymbol then


            slot.dfSymbolHolder = makeHolder(host, LEVELS.DISPEL_SYMBOL)
            slot.dfSymbol = slot.dfSymbolHolder:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
            slot.dfSymbol:SetPoint("CENTER")
        end
        if slot.dfSymbol and dispelSpec.symbol and DF.TextStyle then





            DF.TextStyle:Apply(slot.dfSymbol, dispelSpec.symbol, slot.dfSymbolHolder)
        end
    end




























    local pdSpec = style.pandemic









    if isRow and not pdSpec and slot.dfPandemicHolder and not slot.AddPandemicRegion then
        slot.dfPandemicHolder:Hide()
    end




    slot._dfPandemicWanted = pdSpec and true or false










    if isRow and not slot.AddPandemicRegion then
        if slot.dfCD then
            local cdOn = (style.cooldown == nil or style.cooldown.show ~= false)
            slot.dfCD:SetShown(cdOn)



            slot._dfCDOff = not cdOn
        end
        if slot.dfDurHolder then
            slot.dfDurHolder:SetShown((style.duration and style.duration.show) and true or false)
        end
        if slot.dfStackHolder then
            slot.dfStackHolder:SetShown((style.stacks and style.stacks.show) and true or false)
        end
        if slot.dfBar then
            slot.dfBar:SetShown((style.bar and style.bar.show) and true or false)
        end
        if slot.dfNameHolder then
            slot.dfNameHolder:SetShown((style.spellName and style.spellName.show) and true or false)
        end
        if slot.dfCasterHolder then



            slot.dfCasterHolder:SetShown((style.casterName and style.casterName.show) and true or false)
        end
        if slot.dfDispelHolder then
            slot.dfDispelHolder:SetShown((style.dispel and style.dispel.nativeBorder) and true or false)
        end
        if slot.dfSymbolHolder then
            slot.dfSymbolHolder:SetShown((style.dispel and style.dispel.nativeSymbol) and true or false)
        end
        if slot.dfBorder and not style.border and DF.Border then



            pcall(function()
                DF.Border:StopAnimation(slot.dfBorder)
                DF.Border:Apply(slot.dfBorder, { enabled = false })
            end)
        end
    end
    if isRow and pdSpec then
        if not slot.dfPandemicHolder then



            slot.dfPandemicHolder = makeHolder(host, pdSpec.level or LEVELS.PANDEMIC_BORDER)



            slot.dfPandemicHolder:Hide()
















            if pdSpec.flash then
                local ag = slot.dfPandemicHolder:CreateAnimationGroup()
                ag:SetLooping("REPEAT")
                local half = pdSpec.flash / 2
                local out = ag:CreateAnimation("Alpha")
                out:SetFromAlpha(1); out:SetToAlpha(0.25)
                out:SetDuration(half); out:SetOrder(1)
                local back = ag:CreateAnimation("Alpha")
                back:SetFromAlpha(0.25); back:SetToAlpha(1)
                back:SetDuration(half); back:SetOrder(2)









                slot.dfPandemicFlashAG = ag
                ag:Play()
            end
        end
        local holder = slot.dfPandemicHolder

        if pdSpec.mode == "TINT" then
            if not slot.dfPandemicTint then
                slot.dfPandemicTint = holder:CreateTexture(nil, "OVERLAY")
            end
            local t = slot.dfPandemicTint



            local ins = tonumber(pdSpec.tintInset) or 0
            t:ClearAllPoints()
            t:SetPoint("TOPLEFT", holder, "TOPLEFT", ins, -ins)
            t:SetPoint("BOTTOMRIGHT", holder, "BOTTOMRIGHT", -ins, ins)
            local r, g, b = readColor(pdSpec.tintColor)
            t:SetColorTexture(r, g, b, tonumber(pdSpec.tintAlpha) or 0.4)
        elseif pdSpec.border then




            if not slot.dfPandemicBorder then
                local ok, w = pcall(function()










                    return DF.Border:New(holder, { solidOnly = true, secretRect = true,
                                                   frameLevelOffset = 0 })
                end)
                if ok then slot.dfPandemicBorder = w end
            end
            if slot.dfPandemicBorder then
                local ok, err = pcall(function()
                    local bs = pdSpec.border


                    local bAnimType = bs.animation and bs.animation.type
                    if bs.animation and not (bAnimType and SAFE_OVERLAY_ANIM[bAnimType]) then
                        bs.animation = nil
                    end
                    bs.knownWidth, bs.knownHeight = sx, sy
                    if bs.renderScale == nil then
                        bs.renderScale = tonumber(config.layout and config.layout.scale) or 1
                    end
                    DF.Border:Apply(slot.dfPandemicBorder, bs)
                end)
                if not ok and not warnedPandemicBorder then
                    warnedPandemicBorder = true
                    if DF:DebugActive(DBG) then
                        DF:DebugWarn(DBG, "pandemic border apply failed: %s", tostring(err))
                    end
                end
            end
        end




















        if not slot.AddPandemicRegion then holder:Show() end
    end
end
















local function applyDurationFormatter(b, durSpec)
    if durSpec.textFormat and b.SetTextFormat then
        b:SetTextFormat(durSpec.textFormat.formatString, durSpec.textFormat.components)
    elseif durSpec.formatter then
        b:SetFormatter(durSpec.formatter)
    else
        local def = AuraContainerInbound and AuraContainerInbound.GetDefaultAuraDurationFormatter
              and AuraContainerInbound.GetDefaultAuraDurationFormatter()
        if def then b:SetFormatter(def) end
    end
end













local function supportsDurationTextBinding()
    return C_AuraContainerUtil ~= nil
        and type(C_AuraContainerUtil.ProcessCustomAuraButtonDurationTextOptions) == "function"
end







local function durationTemplateBinding(config, durSpec)
    if config._dfDurBind and config._dfDurBindSpec == durSpec then return config._dfDurBind end
    if not (C_DurationUtil and C_DurationUtil.CreateDurationTextBinding) then return nil end
    local b = C_DurationUtil.CreateDurationTextBinding()




    applyDurationFormatter(b, durSpec)


    if durSpec.expiredText and durSpec.expiredText ~= "" then b:SetExpiredText(durSpec.expiredText) end
    if durSpec.zeroText ~= nil then b:SetZeroDurationText(durSpec.zeroText) end
    if durSpec.updateInterval then b:SetUpdateInterval(durSpec.updateInterval) end
    b:SetEnabled(true)
    config._dfDurBindSpec, config._dfDurBind = durSpec, b
    return b
end










local EMPTY_DUR_SPEC = {}

local function bindNative(slot, config)
    local style = config.style or {}














    local pinnedArt = style.icon and style.icon.staticSpellID
    if slot.dfIcon and slot.SetIcon and not slot._boundIcon and not pinnedArt then
        slot._boundIcon = true
        slot:SetIcon(slot.dfIcon)
    end

    if slot.dfCD and slot.SetDurationCooldown and not slot._boundCD then
        slot._boundCD = true
        slot:SetDurationCooldown(slot.dfCD)
    end


















    local durSpecKey = style.duration or EMPTY_DUR_SPEC
    if slot.dfDur and slot.SetDurationText and slot._dfDurSpec ~= durSpecKey then




        local durSpec = durSpecKey







        local opts = {}
        if supportsDurationTextBinding() then
            if durSpec.textFormat or durSpec.formatter or (durSpec.expiredText and durSpec.expiredText ~= "")
               or durSpec.zeroText ~= nil or durSpec.updateInterval then
                opts.binding = durationTemplateBinding(config, durSpec)
            end


        else
            if durSpec.formatter then opts.formatter = durSpec.formatter end
            if durSpec.expiredText and durSpec.expiredText ~= "" then opts.expiredText = durSpec.expiredText end





            if durSpec.zeroText ~= nil then opts.zeroDurationText = durSpec.zeroText end




            if durSpec.updateInterval then opts.updateInterval = durSpec.updateInterval end
        end









        if durSpec.colorCurve and durSpec.colorProperty ~= nil then












            if config._dfDurColorSpec ~= durSpec then
                config._dfDurColorSpec = durSpec
                config._dfDurColor = { curve = durSpec.colorCurve, property = durSpec.colorProperty }
            end
            opts.textColor = config._dfDurColor
        end



        local ok, err = pcall(slot.SetDurationText, slot, slot.dfDur, opts)
        if ok then
            slot._dfDurSpec = durSpecKey
        elseif not warnedCurve then
            warnedCurve = true
            if DF:DebugActive(DBG) then
                DF:DebugWarn(DBG, "SetDurationText failed: %s", tostring(err))
            end
        end
    end

    if slot.dfStack and slot.SetApplicationCount and not slot._boundStack then
        slot._boundStack = true












        slot:SetApplicationCount(slot.dfStack, {})
    end

    if slot.dfBar and slot.SetDurationBar and not slot._boundBar then
        slot._boundBar = true
        local barSpec = style.bar or {}
        local o = {}
        local interp = resolveEnum(Enum and Enum.StatusBarInterpolation, barSpec.interpolation)
        local dir = resolveEnum(Enum and Enum.StatusBarTimerDirection, barSpec.direction)
        if interp ~= nil then o.interpolation = interp end
        if dir ~= nil then o.direction = dir end
        slot:SetDurationBar(slot.dfBar, o)
    end













    local casterSpec = style.casterName
    if slot.dfCaster and slot.SetCasterName and casterSpec then
        local tok = (casterSpec.showRealm and "R" or "r") .. (casterSpec.classColor and "C" or "c")
        if slot._casterOptTok ~= tok then
            local okC = pcall(slot.SetCasterName, slot, slot.dfCaster, {
                showRealmName = casterSpec.showRealm and true or false,
                useClassColors = casterSpec.classColor and true or false,
            })
            if okC then slot._casterOptTok = tok end
        end
    end

    if slot.dfName and slot.SetSpellName and not slot._boundName then
        slot._boundName = true
        slot:SetSpellName(slot.dfName)
    end














    if slot.dfPandemicHolder and slot.AddPandemicRegion and not slot._boundPandemic then
        local ok, err = pcall(slot.AddPandemicRegion, slot, slot.dfPandemicHolder)
        if ok then
            slot._boundPandemic = true
        elseif not warnedPandemicRegion then
            warnedPandemicRegion = true
            if DF:DebugActive(DBG) then
                DF:DebugWarn(DBG, "AddPandemicRegion failed (build still ok): %s", tostring(err))
            end
        end
    end
































    if slot.dfPandemicFlashAG and slot.AddPandemicActiveAnimation
        and not slot._boundPandemicAnim then
        local okA, errA = pcall(slot.AddPandemicActiveAnimation, slot, slot.dfPandemicFlashAG)
        if okA then
            slot._boundPandemicAnim = true
        elseif not warnedPandemicAnim then
            warnedPandemicAnim = true
            if DF:DebugActive(DBG) then
                DF:DebugWarn(DBG, "AddPandemicActiveAnimation failed, flash stays self-driven: %s",
                    tostring(errA))
            end
        end
    end






























    local pborder = slot.dfBorderPandemic
    if pborder and pborder._declAnims and slot.AddPandemicActiveAnimation
        and not slot._boundPandemicBorderAnim then
        local groups = pborder._declAnims
        local allOK = true
        for i = 1, #groups do
            local g = groups[i]


            if g and not pcall(slot.AddPandemicActiveAnimation, slot, g) then allOK = false end
        end




        if allOK then
            slot._boundPandemicBorderAnim = true
        elseif not warnedPandemicBorderAnim then
            warnedPandemicBorderAnim = true
            DF:DebugWarn(DBG,
                "pandemic border animation hand-over incomplete; effect stays self-driven")
        end
    end




























    if slot.AddPandemicRegion and not slot._boundPandemicCover then



        local cover = slot.dfHealthFillPandemic or slot.dfTintPandemic or slot.dfBorderPandemicHolder
        if cover then
            local ok, err = pcall(slot.AddPandemicRegion, slot, cover)
            if ok then
                slot._boundPandemicCover = true
            elseif not warnedPandemicCover then
                warnedPandemicCover = true
                if DF:DebugActive(DBG) then
                    DF:DebugWarn(DBG, "AddPandemicRegion (cover) failed: %s", tostring(err))
                end
            end
        end
    end

    local dispelSpec = style.dispel
    if dispelSpec then
        if slot.dfAuraBorder and slot.AddDispelTypeTexture
            and (not slot._boundAuraBorder or slot._dfDispelCurveGen ~= DF.dispelCurveGen) then








            local styleName = dispelSpec.style or "Atlas"
            local styleEnum = DF:ResolveDispelTextureStyle(styleName)







            local map, curve
            if styleName == "Color" then
                if DF.GetDispelColorMap then map = DF:GetDispelColorMap() end
                if DF.GetDispelColorCurve then curve = DF:GetDispelColorCurve() end
            end








            local ok, err = pcall(function()
                local opts = {
                    style = styleEnum,
                    customDispelColorMap = map,
                    customDispelColorCurve = curve,
                    showWhenHarmful = dispelSpec.showWhenHarmful ~= false,
                    showWhenHelpful = dispelSpec.showWhenHelpful == true,
                    showIcon = false,
                }



                slot:ClearDispelTypeTextures()
                slot:AddDispelTypeTexture(slot.dfAuraBorder, opts)
            end)
            if ok then
                slot._boundAuraBorder = true
                slot._dfDispelCurveGen = DF.dispelCurveGen




                if slot.dfDispelHolder then slot.dfDispelHolder:SetAlpha(1) end
            else
                if slot.dfDispelHolder then slot.dfDispelHolder:SetAlpha(0) end
                if not warnedDispelBorder then
                    warnedDispelBorder = true
                    if DF:DebugActive(DBG) then
                        DF:DebugWarn(DBG, "AddDispelTypeTexture failed (build still ok): %s", tostring(err))
                    end
                end
            end
        end
        if slot.dfSymbol and slot.SetDispelTypeText and not slot._boundSymbol then
            slot._boundSymbol = true
            local ok, err = pcall(function()
                local opts = {
                    showWhenHarmful = dispelSpec.showWhenHarmful ~= false,
                    showWhenHelpful = dispelSpec.showWhenHelpful == true,






                    customDispelTextMap = DF.GetGameDispelTextMap and DF:GetGameDispelTextMap() or nil,
                }
                slot:SetDispelTypeText(slot.dfSymbol, opts)
            end)
            if not ok and not warnedDispelText then
                warnedDispelText = true
                if DF:DebugActive(DBG) then
                    DF:DebugWarn(DBG, "SetDispelTypeText failed (build still ok): %s", tostring(err))
                end
            end
        end
    end
end












local AXIS = {
    RIGHT = { x = 1, y = 0 }, LEFT = { x = -1, y = 0 },
    UP    = { x = 0, y = 1 }, DOWN = { x = 0, y = -1 },
}


local FLOW_NAME = { RIGHT = "Right", LEFT = "Left", UP = "Up", DOWN = "Down" }


local ROW_POINTS = { TOPLEFT = true, TOPRIGHT = true, BOTTOMLEFT = true, BOTTOMRIGHT = true }










































function DF:ResolveAuraLayoutStep(sizeX, sizeY, spacingX, spacingY, scale, preScaledStep)
    scale = tonumber(scale) or 1
    if preScaledStep == false then
        return sizeX + spacingX, sizeY + spacingY
    end
    return sizeX * scale + spacingX, sizeY * scale + spacingY
end


local function resolveGrowthLayout(L)
    local sx = (L.sizeX or L.size or 32)
    local sy = (L.sizeY or L.size or sx)
    local anchor = (type(L.anchor) == "string" and L.anchor) or "TOPLEFT"
    local growth = (type(L.growth) == "string" and L.growth) or "RIGHT_DOWN"
    local primary, secondary = growth:match("^(%a+)_?(%a*)$")
    primary = primary or "RIGHT"
    local out = {
        sx = sx, sy = sy,
        spX = (L.spacingX or L.spacing or 4),
        spY = (L.spacingY or L.spacing or 4),
        anchor = anchor, primary = primary, secondary = secondary,
        pinPoint = anchor, flowAnchor = anchor, pinX = 0, pinY = 0,
        center = (primary == "CENTER"),
        verticalPrimary = (primary == "UP" or primary == "DOWN"),
    }
    if out.center then


        local vC = (anchor:find("TOP") and 0) or (anchor:find("BOTTOM") and sy) or sy / 2
        local hC = (anchor:find("LEFT") and 0) or (anchor:find("RIGHT") and sx) or sx / 2
        if secondary == "LEFT" or secondary == "RIGHT" then


            out.verticalPrimary = true
            out.vName, out.hName = "Down", FLOW_NAME[secondary] or "Right"
            out.flowAnchor = (secondary == "LEFT") and "TOPRIGHT" or "TOPLEFT"
            out.pinPoint = (secondary == "LEFT") and "RIGHT" or "LEFT"
            out.pinX = (secondary == "LEFT") and (sx - hC) or -hC
            out.pinY = sy / 2 - vC
        else

            out.hName, out.vName = "Right", FLOW_NAME[secondary] or "Down"
            out.flowAnchor = (secondary == "UP") and "BOTTOMLEFT" or "TOPLEFT"
            out.pinPoint = (secondary == "UP") and "BOTTOM" or "TOP"
            out.pinX = sx / 2 - hC
            out.pinY = (secondary == "UP") and (vC - sy) or vC
        end
    elseif out.verticalPrimary then
        out.vName = FLOW_NAME[primary] or "Down"
        out.hName = FLOW_NAME[secondary] or "Right"
    else
        out.hName = FLOW_NAME[primary] or "Right"
        out.vName = FLOW_NAME[secondary] or "Down"
    end







    if not out.center and ROW_POINTS[L.rowPoint] then
        out.pinPoint, out.flowAnchor = L.rowPoint, L.rowPoint
    end
    return out
end


















local function stripReservation(config)
    local bar = config.style and config.style.bar
    if not (bar and bar.show and not bar.fill) then return 0, false end
    return (tonumber(bar.height) or 4) + (tonumber(bar.gap) or 2), bar.position == "TOP"
end
























local function resolvePixelPerfect(handle)
    local cfgPP = handle.config and handle.config.pixelPerfect
    if cfgPP ~= nil then return cfgPP and true or false end
    local ok, pp = pcall(function()
        local host = handle.frame and handle.frame:GetParent()
        local db = host and DF.GetFrameDB and DF:GetFrameDB(host)
        return db and db.pixelPerfect
    end)
    return (ok and pp) and true or false
end




local function ppSnapScaled(v, scale)
    if not v or v == 0 or not DF.PixelPerfect then return v end
    local s = tonumber(scale) or 1
    if s > 0 and s ~= 1 then return DF:PixelPerfect(v * s) / s end
    return DF:PixelPerfect(v)
end








local PP_QUANT_FIELDS = { "size", "sizeX", "sizeY", "spacing", "spacingX", "spacingY" }
local function quantizeLayout(L)
    if type(L) ~= "table" then return L end
    local q = {}
    for k, v in pairs(L) do q[k] = v end
    local scale = tonumber(L.scale) or 1
    for _, k in ipairs(PP_QUANT_FIELDS) do
        if type(q[k]) == "number" then q[k] = ppSnapScaled(q[k], scale) end
    end
    q._ppQuantized = true
    return q
end












local function snapPinOffsets(anchorFrame, anchor, px, py, scale)
    local ok, nx, ny = pcall(function()
        local l, b = anchorFrame:GetLeft(), anchorFrame:GetBottom()
        local w, h = anchorFrame:GetWidth(), anchorFrame:GetHeight()
        local eff = anchorFrame:GetEffectiveScale()
        local _, physH = GetPhysicalScreenSize()
        if not (l and b and w and h and eff and eff > 0 and physH and physH > 0) then return end
        local s = tonumber(scale) or 1
        if s <= 0 then s = 1 end
        local ppu = eff * physH / 768
        local ax = anchor:find("LEFT") and 0 or (anchor:find("RIGHT") and w) or w / 2
        local ay = anchor:find("BOTTOM") and 0 or (anchor:find("TOP") and h) or h / 2
        local rx = (l + ax + px * s) * ppu
        local ry = (b + ay + py * s) * ppu
        return px + (math.floor(rx + 0.5) - rx) / (s * ppu),
               py + (math.floor(ry + 0.5) - ry) / (s * ppu)
    end)
    if ok and nx and ny then return nx, ny, true end
    return px, py, false
end












local function resolveLayoutPin(L, anchorFrame, pp)
    local G = resolveGrowthLayout(L)
    local scale = tonumber(L.scale) or 1
    local px = (L.offsetX or 0) + G.pinX
    local py = (L.offsetY or 0) + G.pinY
    local resolved = true
    if pp then
        px, py, resolved = snapPinOffsets(anchorFrame, G.anchor, px, py, scale)
    end
    return G, px, py, scale, resolved
end





















local function flowLineSlack(sx, spX, records, perLine)
    local styleExtra = 0
    if type(records) == "table" then
        for _, r in ipairs(records) do
            local st = type(r) == "table" and r.style
            local s = st and tonumber(st.scale)
            if s and s > 1 then
                local e = (s - 1) * sx
                if e > styleExtra then styleExtra = e end
            end
        end
    end
    local n = tonumber(perLine) or 1
    if n < 1 then n = 1 end

    return math.min(sx * 0.5 + styleExtra * n, sx + spX - 0.5)
end

local function applyContainerLayout(c, handle)
    local config = handle.config
    local L = config.layout or {}
    local G, px, py, scale, pinResolved = resolveLayoutPin(L, handle.frame, handle._pp)
    local sx = G.sx
    local spX = G.spX
    local wrap = tonumber(L.wrap) or 0








    local headroom = flowLineSlack(sx, spX, config.filter,
        (not G.verticalPrimary and wrap >= 1) and wrap or 1)
    local rowWidth
    if G.verticalPrimary then
        rowWidth = sx + headroom
    elseif wrap and wrap >= 1 then
        rowWidth = wrap * sx + (wrap - 1) * spX + headroom
    end








    local resv, topStrip = stripReservation(config)
    if resv > 0 and handle._pp then resv = ppSnapScaled(resv, scale) end
    local padTop, padBottom = 0, 0
    if resv > 0 then
        if G.vName == "Up" then
            if not topStrip then padBottom = resv end
        elseif topStrip then
            padTop = resv
        end
    end





    handle._ppDbg = { px = px, py = py, resolved = pinResolved, anchor = G.anchor, pin = G.pinPoint, scale = scale }

    pcall(function()
        c:SetScale(scale)





        c:ClearAllPoints()
        c:SetPoint(G.pinPoint, handle.frame, G.anchor, px, py)
    end)









    handle._flowAnchor = G.flowAnchor








    handle._flowPadY = padBottom - padTop
    local setFlowAnchor  = c.SetFlowLayoutAnchorPoint
    local setFlowGrowth  = c.SetFlowLayoutGrowthDirection
    local setFlowMaxLine = c.SetFlowLayoutMaximumLineSize
    local setFlowPadding = c.SetFlowLayoutPadding
    if setFlowAnchor then pcall(setFlowAnchor, c, G.flowAnchor) end
    if setFlowGrowth and AnchorUtil and AnchorUtil.FlowDirection then
        local h = resolveEnum(AnchorUtil.FlowDirection, G.hName)
        local v = resolveEnum(AnchorUtil.FlowDirection, G.vName)
        if h ~= nil and v ~= nil then pcall(setFlowGrowth, c, h, v) end
    end
    if setFlowMaxLine then pcall(setFlowMaxLine, c, rowWidth) end
    if setFlowPadding and (padTop > 0 or padBottom > 0 or c._dfPadApplied) then
        c._dfPadApplied = (padTop > 0 or padBottom > 0) or nil
        pcall(setFlowPadding, c, 0, 0, padTop, padBottom)
    end








    if handle._pp and not pinResolved then
        local f = handle.frame
        local tries = 0
        f:SetScript("OnUpdate", function(fr)
            tries = tries + 1
            local live = handle.backend and handle.backend.container == c








            local gl = fr:GetLeft()
            if issecretvalue and issecretvalue(gl) then gl = nil end
            if not live or gl or tries > 600 then
                fr:SetScript("OnUpdate", nil)
                if live and gl then applyContainerLayout(c, handle) end
            end
        end)
    end
end
































local function recordGroupLayout(base, style)
    if not base or not style then return base end
    local sc, sz = style.scale, style.layout and style.layout.size
    if (not sc or sc == 1) and not sz and style.layoutIndex == nil then return base end
    local out = {}
    for k, v in pairs(base) do out[k] = v end
    if sz then out.elementWidth, out.elementHeight = sz, sz end
    if sc and sc ~= 1 then
        if out.elementWidth then out.elementWidth = out.elementWidth * sc end
        if out.elementHeight then out.elementHeight = out.elementHeight * sc end
    end
    if style.layoutIndex ~= nil then out.layoutIndex = style.layoutIndex end
    return out
end

local function buildGroupLayout(config)
    local L = config.layout or {}
    local sx = (L.sizeX or L.size or 32)
    local sy = (L.sizeY or L.size or sx)
    local spX = (L.spacingX or L.spacing or 4)
    local spY = (L.spacingY or L.spacing or 4)



    local resv = stripReservation(config)
    if resv > 0 and L._ppQuantized then resv = ppSnapScaled(resv, tonumber(L.scale) or 1) end
    return {
        elementWidth    = sx,




        elementHeight   = sy + resv,
        elementSpacing  = spX,
        lineSpacing     = spY,
        groupSpacing    = 0,
        elementSpacingX = spX,
        elementSpacingY = spY,
        gapX            = 0,
    }
end

















local function placeButton(b, scale, point, parent, anchor, x, y)
    b:SetScale(scale)
    b:ClearAllPoints()
    b:SetPoint(point, parent, anchor, x, y)
end

local function layoutRow(handle)
    local config = handle.config
    local L = config.layout or {}
    local sx = (L.sizeX or L.size or 32)
    local sy = (L.sizeY or L.size or sx)
    local spX = (L.spacingX or L.spacing or 4)
    local spY = (L.spacingY or L.spacing or 4)
    local scale = tonumber(L.scale) or 1
    local anchor = (type(L.anchor) == "string" and L.anchor) or "TOPLEFT"
    local growth = (type(L.growth) == "string" and L.growth) or "RIGHT_DOWN"


    local point = (ROW_POINTS[L.rowPoint] and growth:sub(1, 6) ~= "CENTER") and L.rowPoint or anchor
    local wrap = L.wrap or #handle.buttons
    if wrap < 1 then wrap = #handle.buttons end

    local primary, secondary = growth:match("^(%a+)_?(%a*)$")
    local pAxis = AXIS[primary] or AXIS.RIGHT
    local sAxis = AXIS[secondary] or AXIS.DOWN







    local stepX, stepY = DF:ResolveAuraLayoutStep(sx, sy, spX, spY, scale, L.preScaledStep)
    for i, b in ipairs(handle.buttons) do
        local idx = i - 1
        local col = idx % wrap
        local row = math.floor(idx / wrap)
        local x = (L.offsetX or 0) + (pAxis.x * col + sAxis.x * row) * stepX
        local y = (L.offsetY or 0) + (pAxis.y * col + sAxis.y * row) * stepY


        if handle._pp then
            x = ppSnapScaled(x, scale)
            y = ppSnapScaled(y, scale)
        end
        if not pcall(placeButton, b, scale, point, handle.frame, anchor, x, y) and not warnedLayout then
            warnedLayout = true
            DF:DebugWarn(DBG, "layoutRow: slot %d refused placement (forbidden subtree?)", i)
        end
    end
end





























local MISSING_PAD = 2











local MISSING_EMPTY_W = 1

local NativeBackend = {}
NativeBackend.__index = NativeBackend

function NativeBackend.new(handle)
    return setmetatable({ handle = handle }, NativeBackend)
end

function NativeBackend:isNativeSlots() return true end








function NativeBackend:build()
    local handle = self.handle
    local config = handle.config








    local ok, c = pcall(CreateFrame, "AuraContainer", nil, handle.frame, "CustomAuraContainerTemplate")
    if not ok or not c then
        if not warnedCreate then
            warnedCreate = true
            if DF:DebugActive(DBG) then
                DF:DebugWarn(DBG, "CreateFrame(AuraContainer) failed: %s", tostring(c))
            end
        end
        self.container = nil
        return
    end
    self.container = c





    self.builtInTestMode = testShapeFor(handle)





    self.structKey = handle._structKey
    AuraContainer.stats.builds = AuraContainer.stats.builds + 1




    setContainerProviderDeaf(c, not AuraContainer._testMode)

    AuraContainer._probeEditModeSource(c)
    local isOverlay = config.mode == "overlay"
    local isMissing = config.mode == "missing"














    local isSingleSlot = config.singleSlot and not isOverlay and not isMissing
    if isOverlay then
        c:SetAllPoints(handle.frame)
    elseif isMissing then






        c:ClearAllPoints()
        c:SetPoint("TOPRIGHT", handle.frame, "TOPLEFT", -MISSING_PAD, 0)
        local setFlowAnchor = c.SetFlowLayoutAnchorPoint
        if setFlowAnchor then pcall(setFlowAnchor, c, "TOPLEFT") end
        pcall(function() if c.SetMouseClickEnabled then c:SetMouseClickEnabled(false) end end)
        pcall(function() if c.SetMouseMotionEnabled then c:SetMouseMotionEnabled(false) end end)
    else
        applyContainerLayout(c, handle)
    end




    local testMode = testShapeFor(handle)
    local unit = testMode and "player" or config.unit
    if type(unit) == "string" then pcall(function() c:SetUnit(unit) end) end








    if not testMode and config.processingPolicy and type(config.processingPolicy.policy) == "string" then
        local pol = resolveEnum(_G.CustomAuraContainerAuraProcessingPolicy, config.processingPolicy.policy)
        if pol ~= nil then
            local okPol, errPol = pcall(function() c:SetAuraProcessingPolicy(pol, config.processingPolicy.options) end)
            if not okPol and DF:DebugActive(DBG) then DF:DebugWarn(DBG, "SetAuraProcessingPolicy failed: %s", tostring(errPol)) end
        end
    end





    handle._slotCounter = 0








    handle._genCounter = (handle._genCounter or 0) + 1
    handle._gen = handle._genCounter
    local initFn = handle:_makeInitializeFrame(handle._gen)





    local filters = normalizeFilters(config.filter)



    if isSingleSlot and #filters ~= 1 and not config.stackSlots then
        if DF:DebugActive(DBG) then
            DF:DebugWarn(DBG, "singleSlot config has %d filter records; using groups", #filters)
        end
        isSingleSlot = false
    end
    local maxCount = handle:_slotCount()
    local groupLayout
    if isMissing then


        local bw = (config.badge and config.badge.w) or 24
        local bh = (config.badge and config.badge.h) or 24
        local sp = (config.badge and config.badge.spill) or 0
        groupLayout = { elementWidth = bw + 2 * sp + MISSING_PAD, elementHeight = bh }
    elseif not isOverlay then
        groupLayout = buildGroupLayout(config)
    end























    local sortMethod, sortDirection = deriveSort(config)
    self.groupKeys = {}



    self.groupStyles = {}


    self.slotButtons = (isOverlay or isSingleSlot) and {} or nil
    handle._idGateSourceRelative = nil





    if testMode and AuraContainer._ownTestPreview and not isOverlay and not isMissing then








        local testStyles, allStyled, stylesDiffer = {}, true, false
        for _, r in ipairs(filters) do
            if r.style then
                testStyles[#testStyles + 1] = r.style
                if testStyles[1] ~= r.style then stylesDiffer = true end
            else
                allStyled = false
            end
        end
        local perSlotStyles = (allStyled and stylesDiffer and #testStyles > 1) and testStyles or nil



        handle._ownPreviewStyles = (perSlotStyles or testStyles[1]) and {
            perSlot = perSlotStyles,
            single  = (not perSlotStyles) and testStyles[1] or nil,
        } or nil
        filters = {}
    elseif testMode and not isOverlay and not isMissing then












        local category = (filters[1] and filters[1].f:find("HARMFUL")) and "HARMFUL" or "HELPFUL"






































        local testStyles, allStyled, stylesDiffer = {}, true, false
        for _, r in ipairs(filters) do
            if r.style then
                testStyles[#testStyles + 1] = r.style
                if testStyles[1] ~= r.style then stylesDiffer = true end
            else
                allStyled = false
            end
        end
        local perSlotStyles = (allStyled and stylesDiffer and #testStyles > 1) and testStyles or nil
        local testStyle = testStyles[1]
        local testStyleSlots = (not perSlotStyles) and (testStyle and math.min(1, maxCount) or 0) or 0
        local testStyleLayout = recordGroupLayout(groupLayout, testStyle)
        filters = {}





















        if isSingleSlot then






            local okSlot, btn = pcall(c.AddAuraSlot, c, "dfTestSlot", category,
                { initializeFrame = handle:_makeInitializeFrame(handle._gen, 1, nil, testStyle) })
            if okSlot and btn then




                local fa = handle._flowAnchor or "TOPLEFT"
                pcall(btn.ClearAllPoints, btn)
                pcall(btn.SetPoint, btn, fa, c, fa, 0, handle._flowPadY or 0)
                self.slotButtons["dfTestSlot"] = btn
            elseif not okSlot then
                if DF:DebugActive(DBG) then
                    DF:DebugWarn(DBG, "test slot failed: %s", tostring(btn))
                end
            end
        else
            for k = 1, maxCount do
                local key = "dfTest" .. k


                local slotStyle = perSlotStyles and perSlotStyles[k]
                    or ((k <= testStyleSlots) and testStyle or nil)
                local slotLayout = perSlotStyles and recordGroupLayout(groupLayout, slotStyle)
                    or ((k <= testStyleSlots) and testStyleLayout or groupLayout)


                local okGroup, err = pcall(c.AddAuraGroup, c, key, category, {
                    maxFrameCount = 1,
                    initializeFrame = handle:_makeInitializeFrame(handle._gen, k, nil, slotStyle),
                    layout = slotLayout,
                })
                if okGroup then
                    self.groupKeys[#self.groupKeys + 1] = key
                    self.groupStyles[key] = slotStyle
                else
                    if DF:DebugActive(DBG) then
                        DF:DebugWarn(DBG, "test group failed: %s", tostring(err))
                    end
                end
            end
        end
    end
    for i, rec in ipairs(filters) do
        local f = rec.f
        local cf = (not testMode) and recordCandidateFilters(rec, config) or nil
        if not rec.noVisLatch and filterSourceRelative(f, cf) then
            handle._idGateSourceRelative = true
        end
        if AuraUtil and AuraUtil.IsValidFilterString and not AuraUtil.IsValidFilterString(f) then
            if DF:DebugActive(DBG) then
                DF:DebugWarn(DBG, "filter rejected by IsValidFilterString: %s (group skipped)", tostring(f))
            end
        else
            local key = rec.key or ("df" .. i)
            if isOverlay then



                local slotInit = rec.onInit and handle:_makeInitializeFrame(handle._gen, nil, rec.onInit) or initFn








                local host, innerInit = handle.frame, slotInit
                slotInit = function(button)
                    pcall(button.SetAllPoints, button, host)
                    return innerInit(button)
                end
                local okSlot, btn = pcall(c.AddAuraSlot, c, key, f,
                    { initializeFrame = slotInit, candidateFilters = cf,
                      sortMethod = sortMethod, sortDirection = sortDirection })
                if okSlot and btn then
                    pcall(btn.SetAllPoints, btn, handle.frame)
                    self.slotButtons[key] = btn
                elseif not okSlot and DF:DebugActive(DBG) then DF:DebugWarn(DBG, "AddAuraSlot failed: %s", tostring(btn)) end
            elseif isSingleSlot then



                local slotInit = (rec.style or rec.onInit)
                    and handle:_makeInitializeFrame(handle._gen, nil, rec.onInit, rec.style)
                    or initFn

                local fa, padY, innerInit = handle._flowAnchor or "TOPLEFT", handle._flowPadY or 0, slotInit
                slotInit = function(button)
                    pcall(button.ClearAllPoints, button)
                    pcall(button.SetPoint, button, fa, c, fa, 0, padY)
                    return innerInit(button)
                end
                local okSlot, btn = pcall(c.AddAuraSlot, c, key, f,
                    { initializeFrame = slotInit, candidateFilters = cf,
                      sortMethod = sortMethod, sortDirection = sortDirection })
                if okSlot and btn then




                    local fa = handle._flowAnchor or "TOPLEFT"
                    pcall(btn.ClearAllPoints, btn)
                    pcall(btn.SetPoint, btn, fa, c, fa, 0, handle._flowPadY or 0)
                    self.slotButtons[key] = btn
                elseif not okSlot then
                    if DF:DebugActive(DBG) then
                        DF:DebugWarn(DBG, "AddAuraSlot (single-slot row) failed: %s", tostring(btn))
                    end
                end
            else




                local groupInit, recLayout = initFn, groupLayout
                if rec.style or rec.onInit then
                    groupInit = handle:_makeInitializeFrame(handle._gen, nil, rec.onInit, rec.style)
                    recLayout = recordGroupLayout(groupLayout, rec.style)
                end
                local okGroup, err = pcall(c.AddAuraGroup, c, key, f,
                    { maxFrameCount = groupMaxFor(handle, key, maxCount), initializeFrame = groupInit,
                      layout = recLayout, candidateFilters = cf,
                      sortMethod = sortMethod, sortDirection = sortDirection })
                if okGroup then
                    self.groupKeys[#self.groupKeys + 1] = key
                    self.groupStyles[key] = rec.style
                else
                    if DF:DebugActive(DBG) then
                        DF:DebugWarn(DBG, "AddAuraGroup failed: %s", tostring(err))
                    end
                end
            end
        end
    end








    pcall(function() c:SetEnabled(config.enabled ~= false and not testMode) end)













    if testMode and AuraContainer._ownTestPreview then
        if not isOverlay and not isMissing then
            handle:_buildOwnPreview()
        end
    elseif testMode then
        AuraContainer._queueTestBounce()
    end





    if isMissing and handle.badge then







        local sp = (handle.config.badge and handle.config.badge.spill) or 0
        handle.badge:ClearAllPoints()
        if testMode or AuraContainer._badgeParkDebug then





            handle.badge:SetPoint("TOPLEFT", handle.frame, "TOPLEFT", sp, -sp)
        else


            handle.badge:SetPoint("TOPLEFT", c, "TOPLEFT", MISSING_PAD + sp + MISSING_EMPTY_W, -sp)
        end
        handle.badge:Show()
    end

    if DF:DebugActive(DBG) then
        DF:Debug(DBG, "built (native) unit=%s mode=%s groups=%d",
            tostring(config.unit), tostring(config.mode or "row"), #filters)
    end
























    if DF.DebugActive and DF:DebugActive(DBG) then







        local function cfOf(rec) return rec.candidateFilters or config.candidateFilters end


        local detail = (config.unit == "player")
        if not detail then
            for _, rec in ipairs(filters) do
                local cf = cfOf(rec)
                if type(rec.f) == "string" and rec.f:find("HELPFUL", 1, true)
                    and not (cf and cf.includeSpellIDs) then
                    detail = true
                    break
                end
            end
        end

        if detail then
            local function countOf(m)
                if type(m) ~= "table" then return "none" end
                local c = 0
                for _ in pairs(m) do c = c + 1 end
                return tostring(c)
            end
            for gi, rec in ipairs(filters) do
                local cf  = cfOf(rec)

                local src = rec.candidateFilters and "rec"
                    or (config.candidateFilters and "cfg" or "-")
                DF:Debug(DBG, "  group %d key=%s filter=%s cf=%s include=%s exclude=%s",
                    gi, tostring(rec.key), tostring(rec.f), src,
                    cf and countOf(cf.includeSpellIDs) or "no-cf",
                    cf and countOf(cf.excludeSpellIDs) or "no-cf")
            end
        end
    end






    local dlu = handle.config and handle.config.unit
    if dlu and AuraContainer._deathLatchedUnits[dlu]
        and not (handle.config and handle.config.parentDrivenVisibility) then
        pcall(function() handle:_setDeathLatch(true) end)
    end




    if dlu and AuraContainer._invisibleUnits[dlu]
        and not (handle.config and handle.config.parentDrivenVisibility) then
        pcall(function() handle:_setVisLatch(true) end)
    end
end

function NativeBackend:setUnit(unit)


    if testShapeFor(self.handle) then return end
    local c = self.container
    if c and type(unit) == "string" then
        pcall(function() c:SetUnit(unit) end)





        pcall(bounceContainer, c)
    end
end





function NativeBackend:applyLayout()
    local c = self.container



    if not c or self.handle.config.mode == "overlay" or self.handle.config.mode == "missing" then return end
    applyContainerLayout(c, self.handle)





    if self.slotButtons and self.handle.config.singleSlot then
        local fa = self.handle._flowAnchor or "TOPLEFT"
        local py = self.handle._flowPadY or 0
        for _, btn in pairs(self.slotButtons) do
            pcall(btn.ClearAllPoints, btn)
            pcall(btn.SetPoint, btn, fa, c, fa, 0, py)
        end
    end
    if self.groupKeys and c.SetAuraGroupLayout then
        local groupLayout = buildGroupLayout(self.handle.config)
        for _, key in ipairs(self.groupKeys) do






            local gl = recordGroupLayout(groupLayout, self.groupStyles and self.groupStyles[key])
            pcall(c.SetAuraGroupLayout, c, key, gl)
        end
    end






    pcall(bounceContainer, c)
end










function NativeBackend:applyGroupTuning()
    local c = self.container
    if not c then return end
    local mode = self.handle.config.mode





    if mode == "missing" then return end




    if testShapeFor(self.handle) then return end










    local usesSlots = mode == "overlay" or self.handle.config.singleSlot
    if usesSlots then
        if not (self.slotButtons and c.SetAuraSlotCandidateFilters) then return end
    elseif not (self.groupKeys and c.SetAuraGroupMaxFrameCount) then
        return
    end
    local config = self.handle.config
    local maxCount = self.handle:_slotCount()



    local sortMethod, sortDirection = deriveSort(config)
    if sortMethod == nil and _G.AuraContainerSortMethod then
        sortMethod = _G.AuraContainerSortMethod.Default
    end
    if sortDirection == nil and _G.AuraContainerSortDirection then
        sortDirection = _G.AuraContainerSortDirection.Normal
    end



    local cfByKey = {}











    local fsByKey = {}







    self.handle._idGateSourceRelative = nil
    for i, rec in ipairs(normalizeFilters(config.filter)) do
        local key = rec.key or ("df" .. i)
        local cf = recordCandidateFilters(rec, config)
        cfByKey[key] = cf
        fsByKey[key] = rec.f


        if not rec.noVisLatch and filterSourceRelative(rec.f, cf) then
            self.handle._idGateSourceRelative = true
        end
    end





















    local fsMissing
    if usesSlots then



        for key in pairs(self.slotButtons) do
            if fsByKey[key] and c.SetAuraSlotFilterString then
                if not pcall(c.SetAuraSlotFilterString, c, key, fsByKey[key]) then
                    fsMissing = fsMissing or key
                end
            end
            pcall(c.SetAuraSlotCandidateFilters, c, key, cfByKey[key])
            if sortMethod ~= nil and sortDirection ~= nil and c.SetAuraSlotSortMethod then
                pcall(c.SetAuraSlotSortMethod, c, key, sortMethod, sortDirection)
            end
        end
    else
        for _, key in ipairs(self.groupKeys) do
            if fsByKey[key] and c.SetAuraGroupFilterString then
                if not pcall(c.SetAuraGroupFilterString, c, key, fsByKey[key]) then
                    fsMissing = fsMissing or key
                end
            end
            pcall(c.SetAuraGroupMaxFrameCount, c, key, groupMaxFor(self.handle, key, maxCount))


            pcall(c.SetAuraGroupCandidateFilters, c, key, cfByKey[key])
            if sortMethod ~= nil and sortDirection ~= nil then
                pcall(c.SetAuraGroupSortMethod, c, key, sortMethod, sortDirection)
            end
        end
    end
    if fsMissing and not warnedFilterString then
        warnedFilterString = true
        if DF:DebugActive(DBG) then
            DF:DebugWarn(DBG, "filter-string tune rejected for key '%s' (mode=%s) — a consumer let a KEY-SET change onto the tuning path; that must stay structural.",
                tostring(fsMissing), tostring(mode))
        end
    end



    pcall(bounceContainer, c)
end


function NativeBackend:setEnabled(on)
    local c = self.container
    if c then pcall(function() c:SetEnabled(on and true or false) end) end
end










function NativeBackend:refresh()
    local c = self.container
    if not c then return false end
    return pcall(bounceContainer, c)
end










function NativeBackend:teardown(park)
    local c = self.container
    if c then
        AuraContainer.stats.teardowns = AuraContainer.stats.teardowns + 1
        pcall(function() c:SetEnabled(false) end)







        pcall(function() c:Hide() end)
    end
    if not park then
        self.container = nil
        self.slotButtons = nil
    end
end











local function testPoolFor(config)
    local recs = normalizeFilters(config.filter)
    local harmful = recs[1] and recs[1].f:find("HARMFUL")
    local td = DF.TestData





    return config.testEntries
        or (td and ((config.testPool and td[config.testPool])
        or (harmful and td.debuffs or td.buffs)))
end




local function testSlotCount(config, pool)
    local n = config.testMax
        and math.min(config.testMax, config.max or config.testMax)
        or (config.max or 1)
    if pool and #pool > 0 then n = math.min(n, #pool) end
    return math.max(1, n)
end





























local function gcd(a, b)
    while b ~= 0 do a, b = b, a % b end
    return a
end

local function testPoolOffset(config, poolSize, count)
    if config.testEntries or not poolSize or poolSize < 2 then return 0 end



    local n = tonumber(config.testSeed)
    if not n then
        local u = config.unit
        if type(u) ~= "string" then return 0 end
        n = tonumber(u:match("(%d+)$")) or 0
    end
    local step = math.max(1, count or 1)










    if poolSize % step == 0 and (poolSize / step) >= 2 then
        local slots = poolSize / step
        return (((n * (slots - 1)) + math.floor(n / slots)) % slots) * step
    end
    if poolSize / gcd(step, poolSize) < 4 then step = 7 end
    return (n * step) % poolSize
end

local Handle = {}
Handle.__index = Handle

function Handle:_slotCount()
    local mode = self.config.mode
    if mode == "overlay" or mode == "missing" then return 1 end













    if testShapeFor(self) then
        return testSlotCount(self.config, testPoolFor(self.config))
    end
    return self.config.max or 1
end




local applyRecordStyle
local styleConfigFor

function Handle:_acceptSlot(slot, index, recStyle)
    self.buttons[index] = slot





    if recStyle ~= nil then slot.dfImpRecStyle = recStyle end


    styleButton_regions(slot, styleConfigFor(self, slot))
    applyRecordStyle(slot, self, slot.dfImpRecStyle)
end
function Handle:_bindNativeSlot(slot)






    bindNative(slot, styleConfigFor(self, slot))
end











local function formatTestDuration(handle, rem, button)
    local cfg = (button and styleConfigFor(handle, button)) or handle.config
    local durSpec = cfg.style and cfg.style.duration
    local f = durSpec and durSpec.formatter
    if f then
        local ok, s
        if f.FormatNumber then ok, s = pcall(f.FormatNumber, f, rem)
        elseif f.Format then ok, s = pcall(f.Format, f, rem) end
        if ok and type(s) == "string" then return s end
    end
    if rem >= 60 then return math.floor(rem / 60 + 0.5) .. "m" end
    local s = math.ceil(rem)
    return s > 0 and (s .. "s") or ""
end
























function AuraContainer.BindDurationTextPreview(fs, durSpec, dur, store, key)
    if not (fs and durSpec and dur) then return false end
    if not (C_DurationUtil and C_DurationUtil.CreateDurationTextBinding) then return false end
    local b = store and store[key]



    local curveKey = key and (key .. "HasCurve")
    if b and store[curveKey] and not durSpec.colorCurve then
        b:SetEnabled(false)
        b = nil
    end
    if not b then
        b = C_DurationUtil.CreateDurationTextBinding()
        if store then store[key] = b end
        b:SetFontString(fs)
    end
    if store then store[curveKey] = durSpec.colorCurve and true or nil end
    b:SetDuration(dur)



    applyDurationFormatter(b, durSpec)
    if durSpec.expiredText and durSpec.expiredText ~= "" then b:SetExpiredText(durSpec.expiredText) end
    if durSpec.zeroText ~= nil then b:SetZeroDurationText(durSpec.zeroText) end
    if durSpec.updateInterval then b:SetUpdateInterval(durSpec.updateInterval) end



    if durSpec.colorCurve and durSpec.colorProperty ~= nil then
        b:SetTextColorCurve(durSpec.colorCurve, durSpec.colorProperty)
    end
    b:SetEnabled(true)
    return true
end

local function armTestDuration(handle, slot, d, offset)
    if not (C_DurationUtil and C_DurationUtil.CreateDuration) then return false end





    local cfg = styleConfigFor(handle, slot)
    local durSpec = (cfg.style and cfg.style.duration) or {}
    local barSpec = (cfg.style and cfg.style.bar) or {}
    local ok, err = pcall(function()
        local dur = slot._dfTestDurObj
        if not dur then
            dur = C_DurationUtil.CreateDuration()
            slot._dfTestDurObj = dur
        end

        dur:SetTimeFromStart(GetTime() - offset, d)

        if slot.dfBar and slot.dfBar.SetTimerDuration then
            local interp = resolveEnum(Enum and Enum.StatusBarInterpolation, barSpec.interpolation)
            local dir = resolveEnum(Enum and Enum.StatusBarTimerDirection, barSpec.direction)
            if interp == nil then interp = Enum.StatusBarInterpolation.Immediate end
            if dir == nil then dir = Enum.StatusBarTimerDirection.RemainingTime end
            slot.dfBar:SetTimerDuration(dur, interp, dir)
        end


        if slot.dfCD and not slot._dfCDOff then
            if slot.dfCD.SetCooldownFromDurationObject then
                slot.dfCD:SetCooldownFromDurationObject(dur)
            elseif slot.dfCD.SetCooldown then
                slot.dfCD:SetCooldown(GetTime() - offset, d)
            end
        end
        if slot.dfDur then
            AuraContainer.BindDurationTextPreview(slot.dfDur, durSpec, dur, slot, "_dfTestBinding")
        end
    end)
    if not ok then
        if DF:DebugActive(DBG) then
            DF:DebugWarn(DBG, "armTestDuration failed (falling back to ticker): %s", tostring(err))
        end
    end
    return ok
end
















local PANDEMIC_PREVIEW_OPEN_AT = 0.7











local function armTestPandemicWindow(handle, slot, d, gen, elapsed)




    local h1 = slot._dfPandemicWanted and slot.dfPandemicHolder or nil
    local h2 = slot._dfBorderPandemicWanted and slot.dfBorderPandemicHolder or nil


    if slot.dfPandemicHolder and not h1 then slot.dfPandemicHolder:Hide() end
    if slot.dfBorderPandemicHolder and not h2 then slot.dfBorderPandemicHolder:Hide() end
    if not (h1 or h2) then return end
    local function setShown(shown)
        if h1 then h1:SetShown(shown) end
        if h2 then h2:SetShown(shown) end
    end
    setShown(false)
    if not (d and d > 0) then return end
    local openIn = d * PANDEMIC_PREVIEW_OPEN_AT - (elapsed or 0)
    if openIn <= 0 then setShown(true) return end
    C_Timer.After(openIn, function()


        if handle._destroyed or slot._dfTestGen ~= gen then return end
        if not testShapeFor(handle) then return end
        setShown(true)
    end)
end









local function scheduleTestRearm(handle, slot, d, gen, delay)
    C_Timer.After(delay, function()
        if handle._destroyed or slot._dfTestGen ~= gen then return end
        if not testShapeFor(handle) or not slot._dfTestDurObj then return end
        local ok = pcall(function() slot._dfTestDurObj:SetTimeFromStart(GetTime(), d) end)
        if ok then


            if slot.dfCD and slot.dfCD.SetCooldown and not slot._dfCDOff then
                pcall(slot.dfCD.SetCooldown, slot.dfCD, GetTime(), d)
            end

            armTestPandemicWindow(handle, slot, d, gen, 0)
            scheduleTestRearm(handle, slot, d, gen, d)
        end
    end)
end






function Handle:_paintTestSlot(slot, index)
    local pool = testPoolFor(self.config)
    if not pool or #pool == 0 then return end












    local idx = math.max(1, math.min(index, #pool))
    local off = testPoolOffset(self.config, #pool, testSlotCount(self.config, pool))
    local e = pool[((off + idx - 1) % #pool) + 1]


    if slot.SetMouseMotionEnabled then pcall(function() slot:SetMouseMotionEnabled(false) end) end








    local sid, clientName
    if e.spellID and C_Spell and C_Spell.GetSpellName then
        local ok, nm = pcall(C_Spell.GetSpellName, e.spellID)
        if ok and type(nm) == "string" and nm ~= "" then
            clientName = nm
            if nm == e.name then sid = e.spellID end
        end
    end
    if not sid and C_Spell and C_Spell.GetSpellInfo and e._resolvedID ~= false then
        if e._resolvedID then
            sid = e._resolvedID
        else
            local ok, info = pcall(C_Spell.GetSpellInfo, e.name)
            if ok and type(info) == "table" and info.spellID and info.name == e.name then
                e._resolvedID = info.spellID
                sid = info.spellID
            else
                e._resolvedID = false
            end
        end
    end












    if not sid and clientName then sid = e.spellID end









    local dispName = (sid == e.spellID and clientName) or e.name
    if sid and C_Spell.GetOverrideSpell then
        local ok, oid = pcall(C_Spell.GetOverrideSpell, sid)
        if ok and type(oid) == "number" and oid ~= 0 and oid ~= sid then
            local ok2, onm = pcall(C_Spell.GetSpellName, oid)
            if ok2 and type(onm) == "string" and onm ~= "" then
                sid, dispName = oid, onm
            end
        end
    end



    local iconCfg = styleConfigFor(self, slot)
    local iconSpec = iconCfg.style and iconCfg.style.icon
    if slot.dfIcon and not (iconSpec and iconSpec.staticSpellID) then


        local tex = sid and C_Spell and C_Spell.GetSpellTexture and C_Spell.GetSpellTexture(sid)
        if tex or e.icon then slot.dfIcon:SetTexture(tex or e.icon) end
    end
    local barFill = 1
    local nativeBar = false
    do






        local d = e.duration or 0
        if d > 0 then
            local u = self.config.unit
            local useed = (type(u) == "string" and tonumber(u:match("%d+"))) or 0









            local frac = ((index * 7 + useed * 13) % 17) / 17
            local offset = (index * 3 + useed * 5) % math.max(d - 1, 1) + frac
            barFill = (d - offset) / d

            slot._dfTestGen = (slot._dfTestGen or 0) + 1
            if armTestDuration(self, slot, d, offset) then


                slot._dfTestDur, slot._dfTestExpiry = nil, nil
                slot._dfTestText, slot._dfTestTextAt = nil, nil
                slot._dfTestTimed = true
                nativeBar = slot.dfBar and true or false





                armTestPandemicWindow(self, slot, d, slot._dfTestGen, offset)
                scheduleTestRearm(self, slot, d, slot._dfTestGen, d - offset)
            else

                slot._dfTestDur = d
                slot._dfTestExpiry = GetTime() + (d - offset)




                armTestPandemicWindow(self, slot, d, slot._dfTestGen, offset)
                if slot.dfCD and slot.dfCD.SetCooldown and not slot._dfCDOff then
                    slot.dfCD:SetCooldown(GetTime() - offset, d)
                end



                if slot.dfDur then
                    local s = formatTestDuration(self, d - offset, slot)
                    slot.dfDur:SetText(s)
                    slot._dfTestText, slot._dfTestTextAt = s, GetTime()
                end
                AuraContainer._startTestTicker()
            end
        else
            slot._dfTestDur = nil
            slot._dfTestText, slot._dfTestTextAt = nil, nil
            slot._dfTestGen = (slot._dfTestGen or 0) + 1





            if slot._dfTestTimed and slot._dfTestDurObj and slot.dfBar then
                pcall(function() slot._dfTestDurObj:SetTimeFromStart(GetTime(), 86400) end)
                nativeBar = true
            end

            if slot._dfTestBinding then
                pcall(function() slot._dfTestBinding:SetEnabled(false) end)
            end
            if slot.dfDur then




                local zCfg = styleConfigFor(self, slot)
                local durSpec = zCfg.style and zCfg.style.duration
                if durSpec and durSpec.zeroText ~= nil then
                    slot.dfDur:SetText(durSpec.zeroText)
                else
                    local zt = formatTestDuration(self, 0, slot)
                    slot.dfDur:SetText(zt ~= "" and zt or "0")
                end
            end
        end
    end
    if slot.dfStack then slot.dfStack:SetText((e.stacks or 0) > 1 and tostring(e.stacks) or "") end










    if slot.dfBar and not nativeBar then
        slot.dfBar:SetMinMaxValues(0, 1); slot.dfBar:SetValue(barFill)
    end
    if slot.dfName then slot.dfName:SetText(dispName or "") end






    if slot.dfCaster then
        slot.dfCaster:SetText(UnitName and UnitName("player") or "")
    end



    if slot.dfAuraBorder then
        local shown = false
        if e.debuffType then
            local key = (e.debuffType == "Enrage") and "Bleed" or e.debuffType
            local c = DF.db and DF.db.dispelColors and DF.db.dispelColors[key]
            if type(c) == "table" and c.r then
                slot.dfAuraBorder:SetVertexColor(c.r, c.g, c.b)
                shown = true
            elseif AuraUtil and AuraUtil.GetAuraBorderColor then
                shown = pcall(function()
                    local gc = AuraUtil.GetAuraBorderColor(e.debuffType)
                    slot.dfAuraBorder:SetVertexColor(gc:GetRGB())
                end)
            end
        end
        slot.dfAuraBorder:SetShown(shown and true or false)




        if slot.dfDispelHolder then slot.dfDispelHolder:SetAlpha(shown and 1 or 0) end
    end







    if slot.dfSymbol then
        local sym
        if e.debuffType then
            local map = DF.GetGameDispelTextMap and DF:GetGameDispelTextMap()
            sym = map and map[e.debuffType]
        end
        slot.dfSymbol:SetText(sym or "")
        slot.dfSymbol:SetShown(sym and true or false)
    end
























    if self.config.tooltips == true and self.frame then
        self._testTips = self._testTips or {}
        local tip = self._testTips[index]
        if not tip then
            tip = CreateFrame("Frame", nil, self.frame)
            self._testTips[index] = tip
            tip:EnableMouse(true)
            tip:SetScript("OnMouseUp", function(s, button)
                local TL = DF.TestLabels
                if not (TL and TL.HandleClick) then return end
                local owner = s:GetParent()
                for _ = 1, 8 do
                    if not owner or owner.dfIsTestFrame then break end
                    owner = owner.GetParent and owner:GetParent() or nil
                end
                if owner and owner.dfIsTestFrame then TL:HandleClick(owner, button) end
            end)
            local handle = self
            tip:SetScript("OnEnter", function(s)
                if not GameTooltip then return end




                local tt = handle.config.style and handle.config.style.tooltip
                if tt and tt.hideInCombat and UnitAffectingCombat("player") then return end
                local point, ox, oy = "ANCHOR_RIGHT", 0, 0
                if tt then point, ox, oy = tt.point, tt.x or 0, tt.y or 0 end
                GameTooltip:SetOwner(s, point, ox, oy)







                local shown = false
                if s._spellID and GameTooltip.SetSpellByID then
                    shown = pcall(GameTooltip.SetSpellByID, GameTooltip, s._spellID, nil, nil, true)
                    if shown then
                        local title = GameTooltipTextLeft1 and GameTooltipTextLeft1:GetText()
                        if GameTooltip:NumLines() == 0 or title ~= s._name then shown = false end
                    end
                end
                if not shown and s._name then
                    GameTooltip:SetOwner(s, point, ox, oy)
                    GameTooltip:SetText(s._name, 1, 1, 1)
                end
                GameTooltip:Show()
            end)
            tip:SetScript("OnLeave", function() if GameTooltip then GameTooltip:Hide() end end)
        end
        self:_positionTestTip(tip, index)
        tip:SetFrameLevel(self.frame:GetFrameLevel() + 60)
        tip._name = dispName
        tip._spellID = sid
        tip:Show()
    elseif self._testTips and self._testTips[index] then
        self._testTips[index]:Hide()
    end
end



























































local function flowSlotsIntoBox(box, anchorFrame, slots, count, config, pp)
    local AU = AnchorUtil
    if not (AU and AU.CreateFlowLayout and AU.FlowDirection) then return false end
    if not (box and anchorFrame) then return false end

    local L = config.layout or {}
    local G, px, py, scale = resolveLayoutPin(L, anchorFrame, pp)
    local wrap = tonumber(L.wrap) or 0


    local resv, topStrip = stripReservation(config)
    if resv > 0 and pp then resv = ppSnapScaled(resv, scale) end
    local padTop, padBottom = 0, 0
    if resv > 0 then
        if G.vName == "Up" then
            if not topStrip then padBottom = resv end
        elseif topStrip then
            padTop = resv
        end
    end


    local okPin = pcall(function()
        box:SetScale(scale)
        box:ClearAllPoints()
        box:SetPoint(G.pinPoint, anchorFrame, G.anchor, px, py)
    end)
    if not okPin then return false end






    local headroom = flowLineSlack(G.sx, G.spX, config and config.filter,
        (not G.verticalPrimary and wrap >= 1) and wrap or 1)
    local rowWidth
    if G.verticalPrimary then
        rowWidth = G.sx + headroom
    elseif wrap >= 1 then
        rowWidth = wrap * G.sx + (wrap - 1) * G.spX + headroom
    end

    local h = resolveEnum(AU.FlowDirection, G.hName)
    local v = resolveEnum(AU.FlowDirection, G.vName)
    if h == nil or v == nil then return false end

    local gl = buildGroupLayout(config)
    local elements = {}
    for i = 1, count do elements[i] = slots[i] end

    return pcall(function()
        local layout = AU.CreateFlowLayout()



        layout.GetElementSize = function(_, _, element, group)





            local rs = element.dfImpRecStyle
            if rs then
                local cell = recordGroupLayout(gl, rs)
                return cell.elementWidth, cell.elementHeight
            end
            local w, hgt = element:GetSize()
            return group.elementWidth or w, group.elementHeight or hgt
        end
        layout:SetAnchorPoint(G.flowAnchor)
        layout:SetGrowthDirection(h, v)
        layout:SetMaximumLineSize(rowWidth or math.huge)
        layout:SetPadding(0, 0, padTop, padBottom)
        layout:Apply(box, { {
            elements       = elements,
            elementSpacing = gl.elementSpacing,
            lineSpacing    = gl.lineSpacing,
            elementWidth   = gl.elementWidth,
            elementHeight  = gl.elementHeight,
        } })
    end)
end

function Handle:_flowPreviewLayout(slots, count)
    return flowSlotsIntoBox(self._ownPreviewBox, self.frame, slots, count, self.config, self._pp)
end

function Handle:_buildOwnPreview()
    local config = self.config
    local pool = testPoolFor(config)
    local want = testSlotCount(config, pool)
    self._ownPreviewSlots = self._ownPreviewSlots or {}
    local slots = self._ownPreviewSlots




    local box = self._ownPreviewBox
    if not box then
        box = CreateFrame("Frame", nil, self.frame)
        self._ownPreviewBox = box
    end
    pcall(function()
        box:SetFrameStrata(self.frame:GetFrameStrata())
        box:SetFrameLevel(self.frame:GetFrameLevel() + 5)
    end)
    box:Show()




    self._ownPreviewCount = want

    local ps = self._ownPreviewStyles
    for i = 1, want do
        local slot = slots[i]
        if not slot then
            slot = CreateFrame("Frame", nil, box)
            slots[i] = slot
        end
        slot:Show()







        slot.dfImpRecStyle = ps and (ps.perSlot and ps.perSlot[i]
            or (i == 1 and ps.single) or nil) or nil


        self:_acceptSlot(slot, i)
        self:_paintTestSlot(slot, i)
    end




    for i = want + 1, #slots do
        slots[i]:Hide()
        self.buttons[i] = nil
    end

    if want > 0 then
        if not self:_flowPreviewLayout(slots, want) then


            DF:DebugWarn(DBG, "own preview: flow layout unavailable, falling back to layoutRow")
            layoutRow(self)
        end
    elseif box then
        box:Hide()
    end
end













local TEST_TICK = 0.1
function AuraContainer._startTestTicker()
    if AuraContainer._testTicker then return end
    AuraContainer._testTicker = C_Timer.NewTicker(TEST_TICK, function()
        local now = GetTime()







        local textIv = DF.GetAuraDurationUpdateInterval and DF:GetAuraDurationUpdateInterval()
        for h in pairs(AuraContainer._handles or {}) do
            if not h._destroyed and h.buttons then
                for _, b in ipairs(h.buttons) do

                    if b._dfTestDur and (b.dfDur or b.dfBar) then
                        local rem = (b._dfTestExpiry or 0) - now
                        if rem <= 0 then
                            rem = b._dfTestDur
                            b._dfTestExpiry = now + rem
                            if b.dfCD and b.dfCD.SetCooldown and not b._dfCDOff then
                                pcall(function() b.dfCD:SetCooldown(now, b._dfTestDur) end)
                            end
                        end
                        if b.dfDur and (not textIv or not b._dfTestTextAt
                            or (now - b._dfTestTextAt) >= textIv) then
                            local s = formatTestDuration(h, rem, b)
                            if s ~= b._dfTestText then
                                b.dfDur:SetText(s)
                                b._dfTestText = s
                            end
                            b._dfTestTextAt = now
                        end
                        if b.dfBar then b.dfBar:SetValue(rem / b._dfTestDur) end
                    end
                end
            end
        end
    end)
end

function AuraContainer._stopTestTicker()
    if AuraContainer._testTicker then
        AuraContainer._testTicker:Cancel()
        AuraContainer._testTicker = nil
    end
end













local function testSlotScale(handle, slotIndex)
    local ps = handle._ownPreviewStyles
    if not ps then return 1 end
    local st = (ps.perSlot and ps.perSlot[slotIndex])
        or (ps.single and slotIndex == 1 and ps.single)
        or nil
    return (st and tonumber(st.scale)) or 1
end

function Handle:_positionTestTip(tip, index)
    local L = self.config.layout or {}
    local G = resolveGrowthLayout(L)
    local sx, sy, spX, spY = G.sx, G.sy, G.spX, G.spY
    local scale = tonumber(L.scale) or 1


    local mine = testSlotScale(self, index)
    local n = math.max(self:_slotCount(), 1)

    local wrap = G.verticalPrimary and 1 or (tonumber(L.wrap) or 0)
    if wrap < 1 then wrap = n end
    local idx = index - 1




    local resv, topStrip = stripReservation(self.config)
    local inset = 0
    if resv > 0 then
        if G.vName == "Up" then
            inset = (not topStrip) and resv or 0
        else
            inset = topStrip and resv or 0
        end
    end
    local strideY = sy + resv + spY


    local rowFirst = math.floor(idx / wrap) * wrap
    local leadExtra = 0
    for j = rowFirst, idx - 1 do
        leadExtra = leadExtra + (testSlotScale(self, j + 1) - 1) * sx
    end
    tip:SetSize(sx * scale * mine, sy * scale * mine)
    tip:ClearAllPoints()
    if G.center then



        local x, y
        if G.verticalPrimary then



            local colH = inset + n * (sy + resv) + (n - 1) * spY
            x = (L.offsetX or 0) + (G.pinX + ((G.secondary == "LEFT") and -sx / 2 or sx / 2)) * scale
            y = (L.offsetY or 0) + (G.pinY + colH / 2 - inset - idx * strideY - sy / 2) * scale
        else
            local col = idx % wrap
            local row = math.floor(idx / wrap)
            local m = math.min(wrap, n)


            local rowExtra = 0
            for j = rowFirst, rowFirst + m - 1 do
                rowExtra = rowExtra + (testSlotScale(self, j + 1) - 1) * sx
            end
            local rowW = m * sx + (m - 1) * spX + rowExtra
            local rowDir = (G.secondary == "UP") and 1 or -1
            x = (L.offsetX or 0)
                + (G.pinX + col * (sx + spX) + leadExtra - rowW / 2 + sx * mine / 2) * scale
            y = (L.offsetY or 0) + (G.pinY + rowDir * (inset + row * strideY + sy / 2)) * scale
        end
        tip:SetPoint("CENTER", self.frame, G.anchor, x, y)
        return
    end





    local pAxis = AXIS[G.primary] or AXIS.RIGHT
    local sAxis = AXIS[G.secondary] or AXIS.DOWN
    local vSign = (G.vName == "Up") and 1 or -1
    local col = idx % wrap
    local row = math.floor(idx / wrap)
    local x = (L.offsetX or 0)
        + ((pAxis.x * col + sAxis.x * row) * (sx + spX) + pAxis.x * leadExtra) * scale
    local y = (L.offsetY or 0)
        + ((pAxis.y * col + sAxis.y * row) * strideY + pAxis.y * leadExtra + vSign * inset) * scale
    tip:SetPoint(G.pinPoint, self.frame, G.anchor, x, y)
end









































local function recordConfigView(handle, recStyle)
    local view = recStyle._cfgView
    if view and view._src == handle.config then return view end





    view = setmetatable({
        _src   = handle.config,
        style  = recStyle.button,
        layout = recStyle.layout,
    }, { __index = handle.config })
    recStyle._cfgView = view
    return view
end








function styleConfigFor(handle, button)
    local rs = button and button.dfImpRecStyle
    if rs and rs.button then return recordConfigView(handle, rs) end
    return handle.config
end









local function applyRecordHighlight(button, handle, hl)
    if not button then return end
    if not (hl and hl.db and hl.prefix and DF.Border) then
        if button.dfRecHighlightHolder then button.dfRecHighlightHolder:SetShown(false) end
        return
    end
    if not button.dfRecHighlightHolder then
        button.dfRecHighlightHolder = makeHolder(button.dfLevelHost or button, LEVELS.PANDEMIC_BORDER)
        local ok, w = pcall(function()
            return DF.Border:New(button.dfRecHighlightHolder, {
                solidOnly = true, secretRect = true, frameLevelOffset = 0,
            })
        end)
        if ok then button.dfRecHighlight = w end
    end
    if not button.dfRecHighlight then return end
    local lay = handle and handle.config and handle.config.layout
    local sx = lay and (lay.sizeX or lay.size) or nil
    local sy = lay and (lay.sizeY or lay.size) or sx
    local ok = pcall(function()
        local spec = DF.Border:BuildSpec(hl.db, hl.prefix,
            { unit = handle and handle.config and handle.config.unit, frame = button, iconMode = true })
        if not spec then return end
        spec.knownWidth, spec.knownHeight = sx, sy
        spec.animation = nil
        if spec.renderScale == nil then spec.renderScale = tonumber(lay and lay.scale) or 1 end
        DF.Border:Apply(button.dfRecHighlight, spec)
    end)
    button.dfRecHighlightHolder:SetShown(ok and true or false)
end

function applyRecordStyle(button, handle, recStyle)
    if not recStyle then





        if button and button.dfImpBadgeHost then button.dfImpBadgeHost:SetShown(false) end
        if button and button.dfRecHighlightHolder then button.dfRecHighlightHolder:SetShown(false) end
        return
    end

    applyRecordHighlight(button, handle, recStyle.highlight)

    if recStyle.scale and recStyle.scale ~= 1 then
        local lay = handle.config and handle.config.layout
        local sx = lay and (lay.sizeX or lay.size) or 32
        local sy = lay and (lay.sizeY or lay.size) or sx
        button:SetSize(sx * recStyle.scale, sy * recStyle.scale)
    end

    local bs = recStyle.badge
    if bs then
        local sz = bs.size or 12







        if not button.dfImpBadgeHost then
            button.dfImpBadgeHost = CreateFrame("Frame", nil, button)
            button.dfImpBadge = button.dfImpBadgeHost:CreateTexture(nil, "OVERLAY", nil, 6)
            button.dfImpMark = button.dfImpBadgeHost:CreateTexture(nil, "OVERLAY", nil, 7)
        end
        local host = button.dfImpBadgeHost
        host:SetAllPoints(button)
        host:SetFrameLevel(button:GetFrameLevel() + 13)
        local b, m = button.dfImpBadge, button.dfImpMark
        b:SetTexture("Interface\\AddOns\\DandersFrames\\Media\\DF_AlertBadge")
        m:SetTexture("Interface\\AddOns\\DandersFrames\\Media\\DF_AlertMark")







        local inset = sz / 4
        local ux = tonumber(bs.offsetX) or 0
        local uy = tonumber(bs.offsetY) or 0
        local pt = bs.point or "TOPRIGHT"


        local dx = (pt == "TOPLEFT" or pt == "BOTTOMLEFT") and inset or -inset
        local dy = (pt == "BOTTOMLEFT" or pt == "BOTTOMRIGHT") and inset or -inset
        for _, t in ipairs({ b, m }) do
            t:ClearAllPoints()
            t:SetSize(sz, sz)
            t:SetPoint("CENTER", button, pt, ux + dx, uy + dy)
        end
        b:SetVertexColor(readColor(bs.color))
        m:SetVertexColor(readColor(bs.markColor))



        host:SetShown(true)
        b:SetShown(true)
        m:SetShown(true)
    elseif button.dfImpBadgeHost then




        button.dfImpBadgeHost:SetShown(false)
    end
end








function Handle:_makeInitializeFrame(gen, fixedIndex, onInit, recStyle, seqStart)
    local handle = self
    local seq = seqStart

















    local testShape = self.backend and self.backend.builtInTestMode
    if testShape == nil then testShape = testShapeFor(self) end
    return function(button)
        local ok, err = pcall(function()
            if handle._destroyed or handle._gen ~= gen or not button then return end
            local i = (handle._slotCounter or 0) + 1
            handle._slotCounter = i




            if button.SetMouseClickEnabled then button:SetMouseClickEnabled(false) end








            if button.SetMouseMotionEnabled then
                button:SetMouseMotionEnabled(handle.config.tooltips == true and not AuraContainer._testMode)
            end



            if handle.config.mode ~= "missing" then









                handle:_acceptSlot(button, i, recStyle)
                if testShape then






                    local testIndex
                    if seq then
                        testIndex = seq
                        seq = seq + 1
                    else
                        testIndex = fixedIndex or i
                    end
                    button._dfTestIndex = testIndex
                    handle:_paintTestSlot(button, testIndex)
                else
                    handle:_bindNativeSlot(button)
                end
            end
        end)









        if not ok and not warnedInitFrame then
            warnedInitFrame = true
            if DF:DebugActive(DBG) then
                DF:DebugWarn(DBG, "initializeFrame failed (slot art may be incomplete): %s",
                    tostring(err))
            end
        end














        if onInit and button and not handle._destroyed and handle._gen == gen
            and handle.config.mode ~= "missing" and not testShape then
            local okHook, errHook = pcall(onInit, button)
            if not okHook and not warnedInitHook then
                warnedInitHook = true
                if DF:DebugActive(DBG) then
                    DF:DebugWarn(DBG, "initializeFrame consumer hook failed (slot carriers "
                        .. "will be missing until the out-of-combat rebuild): %s", tostring(errHook))
                end
            end
        end
    end
end

function Handle:GetFrame() return self.frame end



function Handle:GetAlphaHost() return self.frame end





function Handle:GetOverlaySlots()
    local b = self.backend
    return (b and b.slotButtons) or nil
end



function Handle:GetBadgeFrame() return self.badge end






function Handle:SetBadgeSize(w, h)
    if self.config.mode ~= "missing" or not self.badge then return end
    local badge = self.config.badge or {}
    self.config.badge = badge
    if badge.w == w and badge.h == h then return end
    badge.w, badge.h = w, h
    local sp = badge.spill or 0
    self.frame:SetSize(w + 2 * sp, h + 2 * sp)
    self.badge:SetSize(w, h)
    local backend = self.backend
    local c = backend and backend.container
    if c and backend.groupKeys and c.SetAuraGroupLayout then
        local cellLayout = { elementWidth = w + 2 * sp + MISSING_PAD, elementHeight = h }
        for _, key in ipairs(backend.groupKeys) do
            pcall(function() c:SetAuraGroupLayout(key, cellLayout) end)
        end
        pcall(bounceContainer, c)
    end
end








function Handle:SetBadgeSpill(sp)
    if self.config.mode ~= "missing" or not self.badge then return end






    sp = math.max(0, tonumber(sp) or 0)
    local badge = self.config.badge or {}
    self.config.badge = badge
    if (badge.spill or 0) == sp then return end
    badge.spill = sp
    local bw, bh = badge.w or 24, badge.h or 24
    self.frame:SetSize(bw + 2 * sp, bh + 2 * sp)
    self.badge:ClearAllPoints()
    local backend = self.backend
    local c = backend and backend.container
    if c then

        self.badge:SetPoint("TOPLEFT", c, "TOPLEFT", MISSING_PAD + sp + MISSING_EMPTY_W, -sp)
        if backend.groupKeys and c.SetAuraGroupLayout then
            local cellLayout = { elementWidth = bw + 2 * sp + MISSING_PAD, elementHeight = bh }
            for _, key in ipairs(backend.groupKeys) do
                pcall(function() c:SetAuraGroupLayout(key, cellLayout) end)
            end
        end
    else
        self.badge:SetPoint("TOPLEFT", self.frame, "TOPLEFT", sp, -sp)
    end
end

function Handle:GetUnit()  return self.config.unit end




function Handle:SetPoint(...) self.frame:SetPoint(...) end
function Handle:ClearAllPoints() self.frame:ClearAllPoints() end
function Handle:SetSize(w, h) self.frame:SetSize(w, h) end

function Handle:Enable() self:_applyEnabled(true) end
function Handle:Disable() self:_applyEnabled(false) end
function Handle:SetShown(shown)
    shown = shown and true or false
    self._intendedShown = shown
    self:_applyVisibility()
    self:_applyEnabled(shown)
end











function Handle:SetIntentShown(shown)
    self._intendedShown = shown and true or false
    self:_applyVisibility()
end











function Handle:_applyVisibility()
    if self._destroyed then return end





    if self.config and self.config.parentDrivenVisibility then return end






    local latched = (not self._previewFrame) and (self._deathLatched or handleVisDark(self))
    local want = (self._intendedShown ~= false) and not latched



    local watch = AuraContainer._providerWatch
    if watch and watch._fakeActive and watch._hidden[self] then want = false end
    if self.frame:IsShown() == want then self._visRetry = nil; return end
    local okOver, over = pcall(self.frame.IsMouseOver, self.frame)
    local blocked = (okOver and over)
        or not pcall(self.frame.SetShown, self.frame, want)
        or self.frame:IsShown() ~= want
    if not blocked then
        self._visRetry = nil
    elseif not self._visRetry then
        self._visRetry = true
        C_Timer.After(0.25, function()
            self._visRetry = nil
            self:_applyVisibility()
        end)
    end
end





local function safeHideWindow(frame, stillWanted)
    if not frame or not frame:IsShown() then return end
    if stillWanted and not stillWanted() then return end
    local okOver, over = pcall(frame.IsMouseOver, frame)
    if (okOver and over) or not pcall(frame.Hide, frame) or frame:IsShown() then
        C_Timer.After(0.25, function() safeHideWindow(frame, stillWanted) end)
    end
end































function Handle:_pushEngineDark()
    local c = self.container
    if not c or not c.SetAuraGroupEnabled or not c.IsAuraGroupEnabled then return true end
    if not self.groupKeys then return true end


    local wantEnabled = not ((self._deathLatched or handleVisDark(self)) and true or false)
    local ok = true
    for _, key in ipairs(self.groupKeys) do
        local okRead, isEnabled = pcall(c.IsAuraGroupEnabled, c, key)
        local secretEn = issecretvalue and issecretvalue(isEnabled) or false
        if okRead and not secretEn and isEnabled ~= wantEnabled then
            if not pcall(c.SetAuraGroupEnabled, c, key, wantEnabled) then ok = false end
        end
    end
    return ok
end





function Handle:_queueDarkReplay(ok)
    if not ok then
        self._pendingTuning = true
        self:_registerRegen()
    end
end

function Handle:_setDeathLatch(on)
    on = on or nil
    if self._deathLatched == on then return end
    self._deathLatched = on
    self:_applyVisibility()
    self:_queueDarkReplay(self:_pushEngineDark())
    if not on then






        self:Refresh()
    end
end












function Handle:_setVisLatch(_on)
    local want = handleVisDark(self) or nil
    if self._visLatched == want then return end
    self._visLatched = want
    self:_applyVisibility()


    self:_queueDarkReplay(self:_pushEngineDark())
    if not want then self:Refresh() end
end












local GATE_TRAIL_MAX = 60
AuraContainer._gateTrail = AuraContainer._gateTrail or {}
local function GateLog(fmt, ...)
    local ok, line = pcall(string.format, fmt, ...)
    if ok then
        local t = AuraContainer._gateTrail
        t[#t + 1] = date("%H:%M:%S") .. "  " .. line
        if #t > GATE_TRAIL_MAX then table.remove(t, 1) end
    end
    DF:Debug("IDGATE", fmt, ...)
end





function Handle:_applyEnabled(on)
    on = on and true or false
    self.config.enabled = on
    if self.backend then self.backend:setEnabled(on) end
end






function Handle:SetUnit(unit)
    self.config.unit = unit
    self:_updateDynRefresh()






    self:_setDeathLatch(AuraContainer._deathLatchedUnits[unit] or nil)


    self:_setVisLatch(AuraContainer._invisibleUnits[unit] or nil)





    if self.config.dfGate and self.backend and self.backend.applyGroupTuning then
        pcall(self.backend.applyGroupTuning, self.backend)
    end
    if self.backend then self.backend:setUnit(unit) end
end











function Handle:_ppPrepare()
    self._pp = resolvePixelPerfect(self)



    self._ppCacheAt = (DF.GetPixelScale and DF:GetPixelScale()) or nil
    local L = self.config and self.config.layout
    if self._pp and type(L) == "table" and not L._ppQuantized then
        self.config.layout = quantizeLayout(L)
    end
end

function Handle:ApplyStyle(style, layout)
    if type(style) == "table" then
        self.config.style = style
    end
    if type(layout) == "table" then
        self.config.layout = layout
    end
    self:_ppPrepare()




    if AuraContainer.AurasRestricted() then
        self._pendingRestyle = true
        self:_registerRegen()
        return
    end





    local native = self.backend and self.backend:isNativeSlots()
    if native then
        if self.backend.applyLayout then self.backend:applyLayout() end
    elseif self.config.mode ~= "overlay" then
        layoutRow(self)
    end
    for i, b in ipairs(self.buttons) do
        local ok, err = pcall(function()



            styleButton_regions(b, styleConfigFor(self, b))






            applyRecordStyle(b, self, b.dfImpRecStyle)
            if native then






                if (self.backend and self.backend.builtInTestMode) then










                    self:_paintTestSlot(b, b._dfTestIndex or i)
                else




                    bindNative(b, styleConfigFor(self, b))
                end
            end
        end)
        if not ok and not warnedRestyle then
            warnedRestyle = true
            if DF:DebugActive(DBG) then
                DF:DebugWarn(DBG, "ApplyStyle restyle failed: %s", tostring(err))
            end
        end
    end















    if self._ownPreviewBox and self._ownPreviewSlots then
        local count = math.min(self._ownPreviewCount or 0, #self._ownPreviewSlots)
        if count > 0 then self:_flowPreviewLayout(self._ownPreviewSlots, count) end
    end
end















function Handle:Rebuild(config, structKey)
    if type(config) == "table" then
        self.config = config
    end
    if structKey ~= nil then self._structKey = structKey end
    self:_rebuild()
end





























function groupMaxFor(handle, key, maxCount)
    local o = handle and handle._groupMax
    local n = o and o[key]
    if type(n) ~= "number" then return maxCount end
    if n < 0 then n = 0 end
    if type(maxCount) == "number" and n > maxCount then n = maxCount end
    return math.floor(n)
end

local function sameCaps(a, b)
    if a == b then return true end
    if type(a) ~= "table" or type(b) ~= "table" then return false end
    for k, v in pairs(a) do if b[k] ~= v then return false end end
    for k in pairs(b) do if a[k] == nil then return false end end
    return true
end

function Handle:SetGroupMaxOverrides(caps)
    if type(caps) ~= "table" then caps = nil end
    if sameCaps(self._groupMax, caps) then return false end
    self._groupMax = caps
    if testShapeFor(self) then return true end
    local be = self.backend
    local c = be and be.container
    if not (c and be.groupKeys and c.SetAuraGroupMaxFrameCount) then return true end
    local maxCount = self:_slotCount()
    for _, key in ipairs(be.groupKeys) do
        pcall(c.SetAuraGroupMaxFrameCount, c, key, groupMaxFor(self, key, maxCount))
    end
    pcall(bounceContainer, c)
    return true
end

function Handle:ApplyTuning(tuning)
    if type(tuning) == "table" then
        self.config.max = tuning.max
        self.config.sort = tuning.sort
        self.config.candidateFilters = tuning.candidateFilters








        if tuning.filter ~= nil then self.config.filter = tuning.filter end
    end


    if testShapeFor(self) then
        self:_rebuild()
        return
    end
    if self.backend and self.backend.applyGroupTuning then
        self.backend:applyGroupTuning()
    end






    self:_pushEngineDark()
end






local function helperGateHandleIsOurs(h)
    local cfg = h and h.config
    return (cfg and cfg.dfGate) and true or false
end















function AuraContainer.SetHelperGate(dark)
    helperGateDark = dark and true or false
    local n, hSkip = 0, 0
    for h in pairs(AuraContainer._handles or {}) do
        local b = h and h.backend
        if b and b.applyGroupTuning and not h._destroyed and helperGateHandleIsOurs(h) then




            local ok = pcall(b.applyGroupTuning, b)
            if ok then n = n + 1 else hSkip = hSkip + 1 end
        elseif h and h.config and h.config.dfGate then



            hSkip = hSkip + 1
        end
    end






    local deferred = 0
    for h in pairs(AuraContainer._slotHandles or {}) do
        if h.config and h.config.dfGate and h._applyHelperGate then
            local ok, applied, queued = pcall(h._applyHelperGate, h)
            if ok and applied then
                n = n + 1
                if queued then deferred = deferred + 1 end
            end
        end
    end



    return n, deferred, hSkip
end

function AuraContainer.GetHelperGate() return helperGateDark end






















function AuraContainer.GetHelperHandleStatus()
    local total, live, dark = 0, 0, 0
    for h in pairs(AuraContainer._handles or {}) do
        if h and h.config and h.config.dfGate then
            total = total + 1
            if h.backend and h.backend.applyGroupTuning and not h._destroyed then
                live = live + 1
            end
            if helperGateDark or helperUnitExcluded(h.config.unit) then dark = dark + 1 end
        end
    end
    return total, live, dark
end

function AuraContainer.GetHelperSlotStatus()
    local total, dark, pending, parked = 0, 0, 0, 0
    for h in pairs(AuraContainer._slotHandles or {}) do
        if h and h.config and h.config.dfGate then
            total = total + 1
            if h.parked then parked = parked + 1 end
            if h._pendingTuning then pending = pending + 1 end


            if helperGateDark or helperUnitExcluded(h.owner and h.owner.unit) then
                dark = dark + 1
            end
        end
    end
    return total, dark, pending, parked
end

function AuraContainer.SetHelperExcludedRoles(roles)
    helperExcludedRoles = roles
    return AuraContainer.SetHelperGate(helperGateDark)
end

function AuraContainer.GetHelperExcludedRoles() return helperExcludedRoles end







function AuraContainer.SetHelperAllowedPlayers(map)
    helperAllowedPlayers = map
    return AuraContainer.SetHelperGate(helperGateDark)
end

function AuraContainer.GetHelperAllowedPlayers() return helperAllowedPlayers end















local PIH_REGEN_EVENTS = { "PLAYER_REGEN_ENABLED", "PLAYER_ROLES_ASSIGNED",
                           "GROUP_ROSTER_UPDATE", "PLAYER_SPECIALIZATION_CHANGED",
                           "ACTIVE_TALENT_GROUP_CHANGED" }



local helperGateRegen = CreateFrame("Frame")
helperGateRegen:Hide()
local helperGateRegistered = false
helperGateRegen:SetScript("OnEvent", function(self)
    self:Show()
end)
helperGateRegen:SetScript("OnUpdate", function(self)
    self:Hide()
    AuraContainer.SetHelperGate(helperGateDark)
end)


function AuraContainer.SetHelperGateActive(active)
    active = active and true or false
    if active == helperGateRegistered then return end
    helperGateRegistered = active
    if not active then helperGateRegen:Hide() end
    for _, ev in ipairs(PIH_REGEN_EVENTS) do
        if active then helperGateRegen:RegisterEvent(ev)
        else helperGateRegen:UnregisterEvent(ev) end
    end
end







function Handle:Refresh()
    if not self.backend then return false end
    local ok, res = pcall(function() return self.backend:refresh() end)
    if not ok then
        if not warnedRefresh then
            warnedRefresh = true
            if DF:DebugActive(DBG) then
                DF:DebugWarn(DBG, "Refresh bounce failed: %s", tostring(res))
            end
        end
        return false
    end
    return res and true or false
end







function Handle:_updateDynRefresh()
    local prefix = (self.config.autoRefresh ~= false) and dynPrefixOf(self.config.unit) or nil
    self._dynPrefix = prefix
    if prefix then
        if not AuraContainer._dyn then
            AuraContainer._dyn = CreateFrame("Frame")
            AuraContainer._dyn._handles = setmetatable({}, { __mode = "k" })
            AuraContainer._dyn:RegisterEvent("PLAYER_TARGET_CHANGED")
            AuraContainer._dyn:RegisterEvent("PLAYER_FOCUS_CHANGED")
            AuraContainer._dyn:RegisterEvent("UPDATE_MOUSEOVER_UNIT")
            AuraContainer._dyn:SetScript("OnEvent", function(self, event)
                for h in pairs(self._handles) do
                    if h._destroyed then
                        self._handles[h] = nil
                    elseif h._dynPrefix and DYN_EVENT[h._dynPrefix] == event then
                        h:Refresh()
                    end
                end
            end)
        end
        AuraContainer._dyn._handles[self] = true
    elseif AuraContainer._dyn then
        AuraContainer._dyn._handles[self] = nil
    end
end










function Handle:_teardownContainer(park)
    if self.backend then
        self.backend:teardown(park)
        if not park then self.backend = nil end
    end















    if DF.Border then
        for _, slot in pairs(self.buttons) do










            if slot and slot.dfBorder then
                if not pcall(DF.Border.StopAnimation, DF.Border, slot.dfBorder) and not warnedTeardownAnim then
                    warnedTeardownAnim = true
                    DF:DebugWarn(DBG, "_teardownContainer: StopAnimation refused (forbidden subtree?)")
                end
            end
        end
    end




    for _, slot in pairs(self.buttons) do
        if slot and slot._dfTestBinding then
            pcall(function() slot._dfTestBinding:SetEnabled(false) end)
        end
        if slot then slot._dfTestGen = (slot._dfTestGen or 0) + 1 end
    end
    if not park then
        wipe(self.buttons)
        self._slotCounter = 0
    end




    if self._ownPreviewSlots then
        for _, slot in pairs(self._ownPreviewSlots) do
            if slot then
                if DF.Border and slot.dfBorder then DF.Border:StopAnimation(slot.dfBorder) end
                slot:Hide()
            end
        end
    end
    if self._ownPreviewBox then self._ownPreviewBox:Hide() end


    if self._testTips then
        for _, t in pairs(self._testTips) do t:Hide() end
    end


    if self.badge then
        if DF.Border and self.badge.dfBorder then DF.Border:StopAnimation(self.badge.dfBorder) end
        self.badge:Hide()
        self.badge:ClearAllPoints()
        self.badge:SetPoint("TOPLEFT", self.frame, "TOPLEFT", 0, 0)
    end
end

function Handle:Destroy()
    if AuraContainer._dyn then AuraContainer._dyn._handles[self] = nil end
    if AuraContainer._handles then AuraContainer._handles[self] = nil end
    self._destroyed = true






    if self.frame and not (self.config and self.config.parentDrivenVisibility) then
        safeHideWindow(self.frame)
    end


    self._pendingOp = nil
    self._pendingRestyle = nil
    self._pendingTuning = nil
    self:_teardownContainer()
    self:_releaseParked()
end





function Handle:_releaseParked()
    local p = self._parked
    if not p then return end
    self._parked = nil
    if p.backend then pcall(function() p.backend:teardown(false) end) end
end

























function Handle:_parkContainer()
    local be = self.backend
    if not (be and be.container) then return false end


    local key = be.structKey
    if type(key) ~= "string" or key == "" then return false end




    if be.builtInTestMode then return false end


    local old = self._parked
    if old and old.backend and old.backend ~= be then
        pcall(function() old.backend:teardown(false) end)
    end

    local buttons = {}
    for i, slot in pairs(self.buttons) do buttons[i] = slot end
    self._parked = {
        key         = key,
        backend     = be,
        buttons     = buttons,
        gen         = self._gen,
        slotCounter = self._slotCounter,
        flowAnchor  = self._flowAnchor,
        flowPadY    = self._flowPadY,
    }
    self:_teardownContainer(true)
    self.backend = nil
    wipe(self.buttons)
    return true
end








function Handle:_readoptParked()
    local p = self._parked
    if not p then return false end
    if testShapeFor(self) then return false end
    if type(self._structKey) ~= "string" or self._structKey == "" then return false end
    if p.key ~= self._structKey then return false end
    local be = p.backend
    local c  = be and be.container
    if not c then self._parked = nil; return false end

    self._parked = nil
    self.backend      = be
    self._gen         = p.gen
    self._slotCounter = p.slotCounter or 0
    self._flowAnchor  = p.flowAnchor
    self._flowPadY    = p.flowPadY
    wipe(self.buttons)
    for i, slot in pairs(p.buttons) do self.buttons[i] = slot end

    local config = self.config


    setContainerProviderDeaf(c, not AuraContainer._testMode)

    AuraContainer._probeEditModeSource(c)

    if config.mode == "overlay" then
        pcall(function() c:SetAllPoints(self.frame) end)
    elseif config.mode == "missing" then
        pcall(function()
            c:ClearAllPoints()
            c:SetPoint("TOPRIGHT", self.frame, "TOPLEFT", -MISSING_PAD, 0)
        end)









        if self.badge then
            local sp = (config.badge and config.badge.spill) or 0
            self.badge:ClearAllPoints()
            if AuraContainer._testMode or AuraContainer._badgeParkDebug then
                self.badge:SetPoint("TOPLEFT", self.frame, "TOPLEFT", sp, -sp)
            else
                self.badge:SetPoint("TOPLEFT", c, "TOPLEFT", MISSING_PAD + sp + MISSING_EMPTY_W, -sp)
            end
            self.badge:Show()
        end
    else
        applyContainerLayout(c, self)
    end

    local unit = config.unit
    if type(unit) == "string" then pcall(function() c:SetUnit(unit) end) end
    pcall(function() c:Show() end)
    pcall(function() c:SetEnabled(config.enabled ~= false) end)

    AuraContainer.stats.readopts = (AuraContainer.stats.readopts or 0) + 1






    if be.applyGroupTuning then pcall(function() be:applyGroupTuning() end) end
    self:ApplyStyle()
    return true
end



function Handle:_rebuild()
    if self._destroyed then return end
    if not self:_parkContainer() then self:_teardownContainer() end



    AuraContainer._pacedBuild(self)
end




function Handle:_registerRegen()
    if not AuraContainer._regen then
        AuraContainer._regen = CreateFrame("Frame")
        AuraContainer._regen._handles = setmetatable({}, { __mode = "k" })
        AuraContainer._regen:RegisterEvent("PLAYER_REGEN_ENABLED")


        AuraContainer._regen:RegisterEvent("ADDON_RESTRICTION_STATE_CHANGED")
        AuraContainer._regen:SetScript("OnEvent", function(self)
            local restricted = AuraContainer.AurasRestricted()
            local still = {}
            for h in pairs(self._handles) do
                self._handles[h] = nil
                local op = h._pendingOp
                h._pendingOp = nil
                local restyle = h._pendingRestyle
                h._pendingRestyle = nil
                local tune = h._pendingTuning
                h._pendingTuning = nil

                if op == "destroy" then
                    pcall(function() h:_teardownContainer() end)
                    pcall(function() h:_releaseParked() end)
                elseif not h._destroyed then











                    local rebuilt = false
                    if op then
                        pcall(function()
                            if op == "rebuild" then










                                if not skipNested(h) or not h.backend then
                                    h:_rebuild()
                                    rebuilt = true
                                elseif h.backend then






                                    h.backend:setUnit(h.config.unit)
                                    h.backend:setEnabled(h.config.enabled ~= false)
                                end
                            elseif op == "retarget" then
                                if h.backend then h.backend:setUnit(h.config.unit) end
                            elseif op == "enable" then
                                if h.backend then h.backend:setEnabled(h.config.enabled ~= false) end
                            end
                        end)
                    end






                    if tune and not rebuilt and h.backend and h.backend.applyGroupTuning then
                        pcall(function() h.backend:applyGroupTuning() end)
                    end



                    if restyle and not rebuilt then
                        if restricted then
                            h._pendingRestyle = true
                            still[#still + 1] = h
                        else
                            pcall(function() h:ApplyStyle() end)
                        end
                    end
                end
            end
            for i = 1, #still do self._handles[still[i]] = true end
        end)
    end
    AuraContainer._regen._handles[self] = true
end




function Handle:_queueOp(op)
    local cur = self._pendingOp
    if cur == "destroy" then

    elseif op == "destroy" then
        self._pendingOp = "destroy"
    elseif op == "rebuild" or cur == "rebuild" then
        self._pendingOp = "rebuild"
    elseif cur and cur ~= op then
        self._pendingOp = "rebuild"
    else
        self._pendingOp = op
    end




    if cur and cur ~= self._pendingOp then
        if DF:DebugActive("AURACONTAINER") then
            DF:DebugWarn("AURACONTAINER", "combat op upgrade: %s + %s -> %s (unit=%s)",
                tostring(cur), tostring(op), tostring(self._pendingOp),
                tostring(self.config and self.config.unit))
        end
    end
    self:_registerRegen()
end


function Handle:_deferRebuild()
    AuraContainer.stats.defers = AuraContainer.stats.defers + 1
    self:_queueOp("rebuild")
end




























function Handle:ApplyZOrder(cfg)
    local f = self.frame
    cfg = cfg or self.config
    if not f or not cfg then return end
    local parent = f:GetParent()
    if not parent then return end
    f:SetFrameLevel(math.max(0, parent:GetFrameLevel() + (cfg.frameLevelOffset or 40)))
    if cfg.frameStrata then
        f:SetFrameStrata(cfg.frameStrata)
        self._strataPinned = true
    elseif self._strataPinned then
        f:SetFrameStrata(parent:GetFrameStrata())
        self._strataPinned = nil
    end
end

function Handle:_applyZOrder()
    self:ApplyZOrder(self.config)
end

function Handle:_build()
    self:_applyZOrder()
    self:_ppPrepare()



    if not self:_readoptParked() then
        self.backend = NativeBackend.new(self)
        self.backend:build()
    end
    self:_updateDynRefresh()
end




function Handle:OnTestModeChanged()
    self:_rebuild()
end




function Handle:SetTestMax(n)
    n = tonumber(n)
    if self.config.testMax == n then return end
    self.config.testMax = n
    if testShapeFor(self) then self:_rebuild() end
end





































local function ensureProviderWatch()
    if AuraContainer._providerWatch then return end
    local f = CreateFrame("Frame")
    AuraContainer._providerWatch = f
    f._hidden = setmetatable({}, { __mode = "k" })
    f._fakeActive = false


    local function parkAll(watch)
        watch._fakeActive = true
        for h in pairs(AuraContainer._handles or {}) do
            if not h._destroyed and not (h.config and h.config.parentDrivenVisibility)
            and h:GetFrame():IsShown() then
                watch._hidden[h] = true
                safeHideWindow(h:GetFrame(), function() return watch._hidden[h] end)
            end
        end
    end



    local function unpark(watch)
        watch._fakeActive = false
        for h in pairs(watch._hidden) do watch._hidden[h] = nil end
    end
























    local function sweepStranded()


        if AuraContainer._inlineDispatch ~= "NESTED" then return end
        if AuraContainer._ownsProviderSwitch then return end
        local switch = C_UnitAuras and C_UnitAuras.SwitchAuraDataProvider
        local reset  = C_UnitAuras and C_UnitAuras.ResetAuraDataProvider
        if not (switch and reset) then return end


        AuraContainer._ownsProviderSwitch = true
        local okS = pcall(switch)
        local okR = pcall(reset)
        if okS and not okR then
            for _ = 1, 3 do
                if pcall(reset) then okR = true; break end
            end
        end
        AuraContainer._ownsProviderSwitch = false

        if okS and not okR then



            DF:DebugWarn(DBG, "stranding sweep left the fake provider installed — retrying")
            local function retry(n)
                if pcall(reset) or n <= 0 then return end
                C_Timer.After(0.25, function() retry(n - 1) end)
            end
            retry(20)
        elseif not okS then

            DF:DebugWarn(DBG, "stranding sweep skipped: SwitchAuraDataProvider refused")
        end
    end





    local function rebirthAll(watch)
        unpark(watch)
        local function rebirth(h)
            if h._destroyed then return end
            pcall(function() h:_rebuild() end)
            pcall(function() h:_applyVisibility() end)
        end
        local later, n = {}, 0
        for h in pairs(AuraContainer._handles or {}) do
            if not h._destroyed then
                if not (h.config and h.config.parentDrivenVisibility)
                    and h:GetFrame():IsShown() then
                    rebirth(h)
                else
                    n = n + 1
                    later[n] = h
                end
            end
        end
        if n == 0 then return end
        local i = 1
        local function drain()
            if AuraContainer._ownsProviderSwitch then return end
            local stop = math.min(i + 24, n)
            while i <= stop do rebirth(later[i]); i = i + 1 end
            if i <= n then C_Timer.After(0, drain) end
        end
        C_Timer.After(0, drain)
    end

    f:RegisterEvent(PROVIDER_EVENT)
    f:SetScript("OnEvent", function(self, _, useRealDataProvider)
        if AuraContainer._ownsProviderSwitch then
            self._fakeActive = false
            return
        end

        if useRealDataProvider then
            self._fakeActive = false
            for h in pairs(self._hidden) do
                self._hidden[h] = nil
                if not h._destroyed then















                    h:_applyVisibility()
                end
            end
            return
        end

        if AuraContainer._providerDeafOK then


            self._fakeActive = false
            return
        end

        parkAll(self)






























        local INLINE_PROVIDER_RESET = true
        local resetNow = C_UnitAuras and C_UnitAuras.ResetAuraDataProvider
        if INLINE_PROVIDER_RESET and resetNow and pcall(resetNow) then



            AuraContainer._inlineDispatch = self._fakeActive and "QUEUED" or "NESTED"
            DF:Debug(DBG, "inline provider reset: dispatch was %s",
                     self._fakeActive and "QUEUED (no gain, safe)" or "NESTED (zero blip; watch for stranded rows)")





        end

        C_Timer.After(0, function()
            if AuraContainer._ownsProviderSwitch then return end
            if not self._fakeActive then



                sweepStranded()
                return
            end
            local reset = C_UnitAuras and C_UnitAuras.ResetAuraDataProvider
            if reset and pcall(reset) then return end
            DF:DebugWarn(DBG, "ResetAuraDataProvider unavailable/failed; rebuilding instead")
            rebirthAll(self)
        end)
    end)
end






































































local SlotHandle = {}
SlotHandle.__index = SlotHandle

















local function layoutSlotButton(button, config, ownerAnchor)
    local L = config and config.layout
    if not (button and L and ownerAnchor) then return end
    local point = (type(L.anchor) == "string" and L.anchor) or "TOPLEFT"
    pcall(button.ClearAllPoints, button)
    pcall(button.SetPoint, button, point, ownerAnchor, point, L.offsetX or 0, L.offsetY or 0)
    if L.scale then pcall(button.SetScale, button, L.scale) end
end



















local function syncSlotHostLevel(button, host)
    if not host then return end
    local okLvl, lvl = pcall(button.GetFrameLevel, button)
    if okLvl and type(lvl) == "number" then pcall(host.SetFrameLevel, host, lvl) end
end

local function makeSlotLevelHost(button)
    local ok, host = pcall(CreateFrame, "Frame", nil, button)
    if not ok or not host then return nil end
    pcall(host.SetAllPoints, host, button)
    syncSlotHostLevel(button, host)
    return host
end



local SLOT_OWNER_WARN_AT = 48

local function ownerOf(frame)
    return frame and frame.dfSlotOwner or nil
end


















local function ownerAlphaHost(frame)
    local owner = frame and frame.dfSlotOwner
    return owner and owner.anchor or nil
end

function AuraContainer:GetSlotOwnerAlphaHost(frame)
    return ownerAlphaHost(frame)
end






local function ensureOwner(frame, unit)
    local owner = ownerOf(frame)
    if owner then return owner end
    if not AuraContainer.IsSupported() then return nil end


    local anchor = CreateFrame("Frame", nil, frame)
    anchor:SetAllPoints(frame)

    local ok, c = pcall(CreateFrame, "AuraContainer", nil, anchor, "CustomAuraContainerTemplate")
    if not ok or not c then
        if DF:DebugActive(DBG) then
            DF:DebugWarn(DBG, "SlotOwner: CreateFrame(AuraContainer) failed: %s", tostring(c))
        end
        return nil
    end
    setContainerProviderDeaf(c, not AuraContainer._testMode)

    AuraContainer._probeEditModeSource(c)
    pcall(c.SetAllPoints, c, anchor)
    if type(unit) == "string" then pcall(c.SetUnit, c, unit) end

    owner = { frame = frame, anchor = anchor, container = c, unit = unit, slots = {}, seq = 0 }
    frame.dfSlotOwner = owner
    AuraContainer.stats.slotOwners = (AuraContainer.stats.slotOwners or 0) + 1














    if DF.UpdateAuraDesignerAppearance then
        pcall(DF.UpdateAuraDesignerAppearance, DF, frame)
    end
    return owner
end






























function AuraContainer:AcquireSlot(frame, slotKey, spec)
    if type(slotKey) ~= "string" or slotKey == "" or type(spec) ~= "table" then return nil end
    if not frame then return nil end


    if frame.dfIsTestFrame or AuraContainer._testMode then return nil end

    local owner = ensureOwner(frame, spec.unit)
    if not owner then return nil end

    local existing = owner.slots[slotKey]
    if existing then










        existing:Restore()
        if spec.config then existing.config = spec.config end
        existing:ApplyTuning(spec.filter, spec.candidateFilters,
            spec.sortMethod, spec.sortDirection)
        if spec.config then
            existing:ApplyStyle(spec.config.style, spec.config.layout)
        end
        return existing
    end















    local slotCount = 0
    for _ in pairs(owner.slots) do slotCount = slotCount + 1 end
    if slotCount >= SLOT_OWNER_WARN_AT and not owner._warnedSlotGrowth then
        owner._warnedSlotGrowth = true
        if DF:DebugActive(DBG) then
            DF:DebugWarn(DBG,
                "SlotOwner: %d slots on one frame (unit=%s). Slots are add-only and never "
                .. "freed -- if this climbs with a slider drag, the Frame Level struct key "
                .. "is minting them.", slotCount, tostring(owner.unit))
        end
    end

    local filter = spec.filter or "HELPFUL"
    local config = spec.config
    local handle = setmetatable({
        owner = owner, key = slotKey, liveFilter = filter, parked = false, config = config,
    }, SlotHandle)






    handle._lastCandidateFilters = applyCasterLock(filter, spec.candidateFilters)
    local declaredCF = handle._cf and handle:_cf() or spec.candidateFilters

    local okS, btn = pcall(owner.container.AddAuraSlot, owner.container, slotKey, filter, {
        candidateFilters = declaredCF,
        sortMethod       = spec.sortMethod,
        sortDirection    = spec.sortDirection,
        initializeFrame  = function(b)




            local host = makeSlotLevelHost(b)
            b.dfLevelHost = host









            if b.SetMouseClickEnabled then pcall(b.SetMouseClickEnabled, b, false) end
            if b.SetMouseMotionEnabled then
                pcall(b.SetMouseMotionEnabled, b,
                    (config and config.tooltips) == true and not AuraContainer._testMode)
            end
            if config then

                if config.frameStrata then pcall(b.SetFrameStrata, b, config.frameStrata) end
                if config.frameLevelOffset then
                    local base = owner.container and owner.container:GetFrameLevel() or 0
                    pcall(b.SetFrameLevel, b, base + config.frameLevelOffset)

                    syncSlotHostLevel(b, host)
                end




                local okR, errR = pcall(styleButton_regions, b, config)
                if not okR and DF:DebugActive(DBG) then DF:DebugWarn(DBG, "SlotOwner styleButton_regions: %s", tostring(errR)) end
                local okB, errB = pcall(bindNative, b, config)
                if not okB and DF:DebugActive(DBG) then DF:DebugWarn(DBG, "SlotOwner bindNative: %s", tostring(errB)) end

                layoutSlotButton(b, config, owner.anchor)
            end








            if host and handle._dfADBaseAlpha then
                pcall(host.SetAlpha, host, handle._dfADBaseAlpha)
            end
            if spec.onInit then
                local okI, err = pcall(spec.onInit, b, host)
                if not okI and DF:DebugActive(DBG) then DF:DebugWarn(DBG, "SlotOwner onInit failed: %s", tostring(err)) end
            end
        end,
    })
    if not okS or not btn then
        if DF:DebugActive(DBG) then
            DF:DebugWarn(DBG, "SlotOwner: AddAuraSlot(%s) failed: %s", slotKey, tostring(btn))
        end
        return nil
    end

    handle.button = btn
    owner.slots[slotKey] = handle
    owner.seq = owner.seq + 1



    AuraContainer._slotHandles = AuraContainer._slotHandles
        or setmetatable({}, { __mode = "k" })
    AuraContainer._slotHandles[handle] = true


    handle._idGateSourceRelative = filterSourceRelative(filter, spec.candidateFilters)






    handle._cfWant = declaredCF






    if AuraContainer._deathLatchedUnits[spec.unit] then
        pcall(function() handle:_setDeathLatch(true) end)
    end
    if AuraContainer._invisibleUnits[spec.unit] then
        pcall(function() handle:_setVisLatch(true) end)
    end



    pcall(owner.container.SetEnabled, owner.container, true)
    return handle
end

function SlotHandle:GetButton() return self.button end













function SlotHandle:GetFrame()     return self.button end
function SlotHandle:Destroy()      return self:Park() end




























function SlotHandle:GetAlphaHost() return self.button and self.button.dfLevelHost or nil end






local function registerSlotRegen(handle)
    local reg = AuraContainer._slotRegen
    if not reg then
        reg = CreateFrame("Frame")

        reg._pending = setmetatable({}, { __mode = "k" })
        reg:RegisterEvent("PLAYER_REGEN_ENABLED")
        reg:RegisterEvent("ADDON_RESTRICTION_STATE_CHANGED")
        reg:SetScript("OnEvent", function(selfFrame)
            local restricted = AuraContainer.AurasRestricted()
            local still = {}
            for h in pairs(selfFrame._pending) do
                selfFrame._pending[h] = nil


                if h._pendingTuning then
                    h._pendingTuning = nil
                    pcall(h._replayTuning, h)
                end
                if h._pendingRestyle and restricted then
                    still[#still + 1] = h
                elseif h._pendingRestyle then
                    h._pendingRestyle = nil
                    pcall(h.ApplyStyle, h)
                end
            end
            for i = 1, #still do selfFrame._pending[still[i]] = true end
        end)
        AuraContainer._slotRegen = reg
    end
    reg._pending[handle] = true
end









function SlotHandle:_pushFilter()
    local c = self.owner and self.owner.container
    if not c then return false end







    local unitHidden = (self._deathLatched or slotVisDark(self)) and true or false
    local anchor = self.owner.anchor
    if anchor then pcall(anchor.SetShown, anchor, not unitHidden) end
    local dark = (self.parked or unitHidden) and true or false




    local want = self.liveFilter
    local ok = pcall(c.SetAuraSlotFilterString, c, self.key, want)



    self._pushedFilter = want
    self._pushOK = ok and true or false





    local cfWant = self:_cf()
    if self._cfWant ~= cfWant then
        local okCF = pcall(c.SetAuraSlotCandidateFilters, c, self.key, cfWant)






        if okCF then self._cfWant = cfWant end
        ok = ok and okCF
    end











    if c.SetAuraSlotEnabled and c.IsAuraSlotEnabled then
        local wantEnabled = not dark
        local okRead, isEnabled = pcall(c.IsAuraSlotEnabled, c, self.key)
        local secretEn = issecretvalue and issecretvalue(isEnabled) or false
        if okRead and not secretEn and isEnabled ~= wantEnabled then
            local okEn = pcall(c.SetAuraSlotEnabled, c, self.key, wantEnabled)



            if okEn then self._enabledPushed = wantEnabled else self._enabledPushed = nil end
            ok = ok and okEn
        end
    end
    return ok
end








function SlotHandle:Park()
    if self.parked then return true end
    self.parked = true
    local ok = self:_pushFilter()
    if not ok then
        self._pendingTuning = true
        registerSlotRegen(self)
    end
    return ok
end



function SlotHandle:Restore()
    if not self.parked then return true end
    self.parked = false




    local c = self.owner and self.owner.container
    if c and self._lastCandidateFilters ~= nil then
        pcall(c.SetAuraSlotCandidateFilters, c, self.key, self:_cf())
    end
    local ok = self:_pushFilter()
    if not ok then
        self._pendingTuning = true
        registerSlotRegen(self)
    end
    return ok
end





function SlotHandle:_setDeathLatch(on)
    on = on or nil
    if self._deathLatched == on then return end
    self._deathLatched = on
    local ok = self:_pushFilter()
    if not ok then
        self._pendingTuning = true
        registerSlotRegen(self)
    end
end






function SlotHandle:_setVisLatch(_on)
    local want = slotVisDark(self) or nil
    if self._visLatched == want then return end
    self._visLatched = want
    local ok = self:_pushFilter()
    if not ok then
        self._pendingTuning = true
        registerSlotRegen(self)
    end
end










function SlotHandle:ApplyTuning(filter, candidateFilters, sortMethod, sortDirection)
    local c = self.owner and self.owner.container
    if not c then return false end
    local filterChanged = false
    if filter ~= nil and filter ~= self.liveFilter then
        self.liveFilter = filter
        filterChanged = true
    end
    local candidatesChanged = candidateFilters ~= nil
    if candidatesChanged then





        candidateFilters = applyCasterLock(self.liveFilter, candidateFilters)
        self._lastCandidateFilters = candidateFilters
    end


    if sortMethod ~= nil then
        self._lastSortMethod    = sortMethod
        self._lastSortDirection = sortDirection or 0
    end


    if filterChanged or candidatesChanged then
        local cf = self._lastCandidateFilters
        self._idGateSourceRelative = filterSourceRelative(self.liveFilter, cf)
    end






    if candidatesChanged and not (self.parked or self._deathLatched or slotVisDark(self)) then
        local cfOut = self:_cf()
        pcall(c.SetAuraSlotCandidateFilters, c, self.key, cfOut)
        self._cfWant = cfOut
    end






    self:_pushFilter()
    if sortMethod ~= nil then
        pcall(c.SetAuraSlotSortMethod, c, self.key, sortMethod, sortDirection or 0)
    end
    return true
end








function SlotHandle:_replayTuning()
    local c = self.owner and self.owner.container
    if not c then return end



    self._cfWant = nil
    self:_pushFilter()
    if self._lastSortMethod ~= nil then
        pcall(c.SetAuraSlotSortMethod, c, self.key, self._lastSortMethod,
            self._lastSortDirection or 0)
    end
end


















function SlotHandle:_cf()
    local cf = self._lastCandidateFilters
    if cf ~= nil and self.config and self.config.dfGate
        and (helperGateDark or helperUnitExcluded(self.owner and self.owner.unit)) then
        return HELPER_GATE_DEAD_CF
    end
    return cf
end




function SlotHandle:_applyHelperGate()
    if self._lastCandidateFilters == nil then return false end













    if self.parked or self._deathLatched or slotVisDark(self) then return false end
    local c = self.owner and self.owner.container
    if not c then return false end















    local cfOut = self:_cf()
    local ok = pcall(c.SetAuraSlotCandidateFilters, c, self.key, cfOut)
    if not ok then
        self._pendingTuning = true
        registerSlotRegen(self)
        return true, true
    end




























    if type(c.UpdateAllAuras) == "function" then
        pcall(c.UpdateAllAuras, c)
    end


    self._cfWant = cfOut
    return true
end









function SlotHandle:ApplyStyle(style, layout)
    local cfg, btn = self.config, self.button
    if not (cfg and btn) then return false end
    if type(style) == "table" then cfg.style = style end
    if type(layout) == "table" then cfg.layout = layout end













    if AuraContainer.AurasRestricted() then
        self._pendingRestyle = true
        registerSlotRegen(self)
        return false
    end













    if not btn.dfLevelHost then
        if DF:DebugActive(DBG) then
            DF:Debug(DBG, "SlotHandle:ApplyStyle deferred -- no dfLevelHost yet (key=%s)",
                tostring(self.key))
        end
        return false
    end
    local ok, err = pcall(styleButton_regions, btn, cfg)
    if not ok and DF:DebugActive(DBG) then DF:DebugWarn(DBG, "SlotHandle:ApplyStyle: %s", tostring(err)) end





    local okB, errB = pcall(bindNative, btn, cfg)
    if not okB and DF:DebugActive(DBG) then DF:DebugWarn(DBG, "SlotHandle:ApplyStyle bindNative: %s", tostring(errB)) end



    layoutSlotButton(btn, cfg, self.owner and self.owner.anchor)
    return ok
end







function SlotHandle:SetAlpha(alpha)
    if type(alpha) ~= "number" then return false end
    local f = self:GetAlphaHost()
    if not f then return false end
    return pcall(f.SetAlpha, f, alpha)
end




function SlotHandle:Release() return self:Park() end










function SlotHandle:GetUnit()
    return self.owner and self.owner.unit or nil
end

function SlotHandle:SetUnit(unit)
    if not (self.owner and self.owner.frame) then return false end
    return AuraContainer:SetSlotOwnerUnit(self.owner.frame, unit)
end



function AuraContainer:SetSlotOwnerUnit(frame, unit)
    local owner = ownerOf(frame)
    if not (owner and owner.container and type(unit) == "string") then return false end
    if owner.unit == unit then return true end

    if DF:DebugActive("AURACONTAINER") then
        DF:Debug("AURACONTAINER", "AD slots: retarget %s -> %s%s", tostring(owner.unit), unit,
            InCombatLockdown() and " (in combat)" or "")
    end






    local ok = pcall(owner.container.SetUnit, owner.container, unit)
    if not ok then
        if DF:DebugActive(DBG) then
            DF:DebugWarn(DBG, "slot owner retarget REFUSED: %s -> %s (owner left on the old"
                .. " token so a repeat call retries; the container is still bound to it)",
                tostring(owner.unit), tostring(unit))
        end
        return false
    end
    owner.unit = unit








    local okU, bound = pcall(owner.container.GetUnit, owner.container)
    if okU and type(bound) == "string" and bound ~= unit then
        if DF:DebugActive(DBG) then
            DF:DebugWarn(DBG, "slot owner retarget MISMATCH: asked for %s, container is bound"
                .. " to %s — this frame will render %s's auras until it is rebuilt.",
                tostring(unit), tostring(bound), tostring(bound))
        end
    end




    local latched = AuraContainer._deathLatchedUnits[unit] or nil
    local invis = AuraContainer._invisibleUnits[unit] or nil
    for _, h in pairs(owner.slots) do
        pcall(function() h:_setDeathLatch(latched) end)
        pcall(function() h:_setVisLatch(invis) end)
















        if h.config and h.config.dfGate then pcall(h._applyHelperGate, h) end
    end









    if not AuraContainer._testMode then reparseContainer(owner.container) end
    return ok
end











local BUILD_BUDGET_MS_COMBAT, BUILD_BUDGET_MS_IDLE = 8, 30
local buildQueue, buildHead, buildTail = {}, 1, 0
local buildFrameStamp, buildSpentMs = nil, 0
local buildDrainer
local burstQueued, burstFrames = 0, 0

local function buildBudgetLeft()
    local now = GetTime()
    if buildFrameStamp ~= now then buildFrameStamp, buildSpentMs = now, 0 end
    return (DF.playerInCombat and BUILD_BUDGET_MS_COMBAT or BUILD_BUDGET_MS_IDLE) - buildSpentMs
end

local function timedBuild(h)
    local t0 = debugprofilestop()
    local ok, err = pcall(h._build, h)
    buildSpentMs = buildSpentMs + (debugprofilestop() - t0)
    if not ok and DF:DebugActive(DBG) then DF:DebugWarn(DBG, "paced build failed: %s", tostring(err)) end
end

local function drainBuilds(self)
    burstFrames = burstFrames + 1
    while buildHead <= buildTail and buildBudgetLeft() > 0 do
        local h = buildQueue[buildHead]
        buildQueue[buildHead] = nil
        buildHead = buildHead + 1

        if h and not h._destroyed and not h.backend then
            timedBuild(h)



            local onBuilt = h.backend and h.config.onBuilt
            if onBuilt then
                local ok, err = pcall(onBuilt, h)
                if not ok and DF:DebugActive(DBG) then DF:DebugWarn(DBG, "onBuilt failed: %s", tostring(err)) end
            end
        end
    end
    if buildHead > buildTail then
        buildHead, buildTail = 1, 0
        self:Hide()
        DF:Debug(DBG, "paced builds: %d deferred, drained over %d frames", burstQueued, burstFrames)
        burstQueued, burstFrames = 0, 0
    end
end

local function pacedBuild(h)






    local cfg = h.config
    if cfg and (cfg.mode == "overlay" or cfg.mode == "missing" or cfg.singleSlot) then
        return h:_build()
    end

    if buildHead > buildTail and buildBudgetLeft() > 0 then
        local t0 = debugprofilestop()
        h:_build()
        buildSpentMs = buildSpentMs + (debugprofilestop() - t0)
        return
    end
    buildTail = buildTail + 1
    buildQueue[buildTail] = h
    burstQueued = burstQueued + 1
    if not buildDrainer then
        buildDrainer = CreateFrame("Frame")
        buildDrainer:SetScript("OnUpdate", drainBuilds)
    end
    buildDrainer:Show()
end
AuraContainer._pacedBuild = pacedBuild

function AuraContainer:Create(parent, config)
    if not AuraContainer.IsSupported() then return nil end
    if not parent or type(config) ~= "table" then
        DF:DebugWarn(DBG, "Create called with bad args (parent/config)")
        return nil
    end




    local cfg = {}
    for k, v in pairs(config) do cfg[k] = v end
    cfg.unit = cfg.unit or "player"
    cfg.mode = cfg.mode or "row"

    local h = setmetatable({ config = cfg, buttons = {} }, Handle)
    AuraContainer._handles = AuraContainer._handles or setmetatable({}, { __mode = "k" })
    AuraContainer._handles[h] = true
    ensureProviderWatch()


    h.frame = CreateFrame("Frame", nil, parent)










    local ancestor = parent
    for _ = 1, 6 do
        if not ancestor then break end
        if ancestor.dfIsTestFrame then
            h._testFrame = true
            if ancestor.dfPreview then h._previewFrame = true end
            break
        end
        ancestor = ancestor.GetParent and ancestor:GetParent() or nil
    end
    if cfg.mode == "missing" then




        local bw = (cfg.badge and cfg.badge.w) or 24
        local bh = (cfg.badge and cfg.badge.h) or 24






        local sp = (cfg.badge and cfg.badge.spill) or 0
        h.frame:SetClipsChildren(true)
        h.frame:SetSize(bw + 2 * sp, bh + 2 * sp)
















        local aspectTmpl = C_XMLUtil and C_XMLUtil.GetTemplateInfo
            and C_XMLUtil.GetTemplateInfo("DisableUntrustedLayoutScriptsTemplate")
            and "DisableUntrustedLayoutScriptsTemplate" or nil
        h.badge = CreateFrame("Frame", nil, h.frame, aspectTmpl)
        h.badge:SetSize(bw, bh)
        h.badge:SetPoint("TOPLEFT", h.frame, "TOPLEFT", sp, -sp)
        h.badge:Hide()
    else


        h.frame:SetAllPoints(parent)






        if cfg.mode ~= "overlay" then
            h.frame:SetScript("OnSizeChanged", function()
                local c = h._pp and h.backend and h.backend.container
                if c then pcall(applyContainerLayout, c, h) end
            end)
        end
    end
    h:_applyZOrder()
    pacedBuild(h)



    local watch = AuraContainer._providerWatch



    if watch and watch._fakeActive and not cfg.parentDrivenVisibility then
        watch._hidden[h] = true


        safeHideWindow(h.frame, function() return watch._hidden[h] end)
    end
    return h
end
































AuraContainer._deathLatchedUnits = AuraContainer._deathLatchedUnits or {}

function AuraContainer.SetUnitDeathLatched(unit, on)
    if type(unit) ~= "string" then return end
    if AuraContainer._testMode then return end



    AuraContainer._deathLatchedUnits[unit] = on and true or nil



    GateLog("death latch %s unit=%s", on and "ON" or "OFF", unit)



    if on and AuraContainer._scheduleLatchTick then AuraContainer._scheduleLatchTick() end
    for h in pairs(AuraContainer._handles or {}) do
        if not h._destroyed and h.config and h.config.unit == unit
            and not h.config.parentDrivenVisibility then
            pcall(function() h:_setDeathLatch(on) end)
        end
    end
    for s in pairs(AuraContainer._slotHandles or {}) do
        if s.owner and s.owner.unit == unit then
            pcall(function() s:_setDeathLatch(on) end)
        end
    end
end










































AuraContainer._invisibleUnits = AuraContainer._invisibleUnits or {}

function AuraContainer.SetUnitVisibilityLatched(unit, on)
    if type(unit) ~= "string" then return end


    if AuraContainer._testMode then return end
    AuraContainer._invisibleUnits[unit] = on and true or nil

    GateLog("visibility latch %s unit=%s", on and "ON" or "OFF", unit)




    if on and AuraContainer._scheduleLatchTick then AuraContainer._scheduleLatchTick() end
    for h in pairs(AuraContainer._handles or {}) do
        if not h._destroyed and h.config and h.config.unit == unit
            and not h.config.parentDrivenVisibility then
            pcall(function() h:_setVisLatch(on) end)
        end
    end
    for s in pairs(AuraContainer._slotHandles or {}) do
        if s.owner and s.owner.unit == unit then
            pcall(function() s:_setVisLatch(on) end)
        end
    end
end







































function AuraContainer.ReconcileUnitLatch(unit)
    if AuraContainer._testMode then return false end
    if type(unit) ~= "string" then return false end
    if not AuraContainer._invisibleUnits[unit] then return false end
    local gone = not UnitExists(unit)
    local visible = false
    if not gone then

        local okv, vis = pcall(UnitIsVisible, unit)
        local secret = issecretvalue and issecretvalue(vis) or false
        if okv and not secret and vis then visible = true end
    end
    if gone or visible then
        AuraContainer.SetUnitVisibilityLatched(unit, nil)
        return true
    end
    return false
end












local LATCH_TICK = 3
local latchTicking = false
local function anyLatched()
    return next(AuraContainer._invisibleUnits) ~= nil
        or next(AuraContainer._deathLatchedUnits) ~= nil
end
local function scheduleLatchTick()
    if latchTicking or AuraContainer._testMode then return end
    if not anyLatched() then return end
    latchTicking = true
    C_Timer.After(LATCH_TICK, function()
        latchTicking = false
        if AuraContainer._testMode then return end
        AuraContainer.ReconcileLatches("latch tick")
        scheduleLatchTick()
    end)
end
AuraContainer._scheduleLatchTick = scheduleLatchTick

function AuraContainer.ReconcileLatches(reason)
    if AuraContainer._testMode then return end
    local cleared = 0

    for unit in pairs(AuraContainer._deathLatchedUnits) do
        local gone = not UnitExists(unit)
        local alive = false
        if not gone then
            local okd, dead = pcall(UnitIsDeadOrGhost, unit)
            local secret = issecretvalue and issecretvalue(dead) or false
            if okd and not secret and not dead then alive = true end
        end
        if gone or alive then
            AuraContainer.SetUnitDeathLatched(unit, nil)
            cleared = cleared + 1
        end
    end

    for unit in pairs(AuraContainer._invisibleUnits) do
        local gone = not UnitExists(unit)
        local visible = false
        if not gone then
            local okv, vis = pcall(UnitIsVisible, unit)
            local secret = issecretvalue and issecretvalue(vis) or false
            if okv and not secret and vis then visible = true end
        end
        if gone or visible then
            AuraContainer.SetUnitVisibilityLatched(unit, nil)
            cleared = cleared + 1
        end
    end












    local healed = 0
    for h in pairs(AuraContainer._handles or {}) do
        if not h._destroyed and h._visLatched and not handleVisDark(h) then
            healed = healed + 1
        end
        pcall(h._setVisLatch, h)
    end
    for s in pairs(AuraContainer._slotHandles or {}) do
        if s._visLatched and not slotVisDark(s) then healed = healed + 1 end
        pcall(s._setVisLatch, s)
    end




    local deathLatched = AuraContainer._deathLatchedUnits
    for h in pairs(AuraContainer._handles or {}) do
        if not h._destroyed and h.config and not h.config.parentDrivenVisibility then
            local want = deathLatched[h.config.unit] or nil
            if (h._deathLatched or nil) ~= want then
                healed = healed + 1
                pcall(h._setDeathLatch, h, want)
            end
        end
    end
    for s in pairs(AuraContainer._slotHandles or {}) do
        local unit = s.owner and s.owner.unit
        if unit then
            local want = deathLatched[unit] or nil
            if (s._deathLatched or nil) ~= want then
                healed = healed + 1
                pcall(s._setDeathLatch, s, want)
            end
        end
    end





    if cleared > 0 then
        GateLog("reconcile (%s): cleared %d stale latch(es)", reason or "sweep", cleared)
    end
    if healed > 0 then
        if DF:DebugActive(DBG) then
            DF:DebugWarn(DBG, "reconcile (%s): %d container(s) were held DARK for a unit that"
                .. " is not latched — a retarget stranded the verdict, or a retune dropped its PLAYER"
                .. " token. Healed. This is the"
                .. " blanking failure class (auras missing until /reload); if it recurs, the"
                .. " actuation has found another way to outlive its unit.",
                tostring(reason or "sweep"), healed)
        end
    end
end























local function safeTxt(v)
    local s = tostring(v)
    return (s:gsub("|", "||"):gsub("[%z\1-\31]", "?"))
end




function AuraContainer.DebugDumpIdentityGate()
    local o = DF:Out("Identity Gate")
    local CAP = 30
    local n = 0
    for h in pairs(AuraContainer._handles or {}) do
        n = n + 1
        if n <= CAP then
            local cfg = h.config or {}
            local unit = cfg.unit


            local fParts, seenF, inc, exc = {}, {}, false, false
            for _, rec in ipairs(normalizeFilters(cfg.filter)) do
                if not seenF[rec.f] then
                    seenF[rec.f] = true
                    fParts[#fParts + 1] = rec.f
                end






                local cf = rec.candidateFilters or cfg.candidateFilters
                if cf and cf.includeSpellIDs then inc = true end
                if cf and cf.excludeSpellIDs then exc = true end
            end
            print(("    " .. DF.OUT.SECTION .. "%d|r mode=%s unit=%s filter=%s inc=%s exc=%s srcRel=%s exists=%s death=%s vis=%s intent=%s shown=%s retry=%s"):format(
                n, safeTxt(cfg.mode or "row"), safeTxt(unit),
                safeTxt(table.concat(fParts, "&")), tostring(inc), tostring(exc),
                tostring(h._idGateSourceRelative or false),
                tostring(type(unit) == "string" and UnitExists(unit) or false),
                tostring(h._deathLatched or false),
                tostring(h._visLatched or false),
                tostring(h._intendedShown ~= false),
                tostring(h.config and h.config.parentDrivenVisibility and "(nested)"
                    or (h.frame and h.frame:IsShown()) or false),
                tostring(h._visRetry or false)))
        end
    end
    if n > CAP then
        o:Line(("… capped at %d lines"):format(CAP), "NEUTRAL")
    end







    local sn = 0
    for s in pairs(AuraContainer._slotHandles or {}) do
        sn = sn + 1
        if sn <= CAP then
            local unit = s.owner and s.owner.unit
            print(("    " .. DF.OUT.SECTION .. "S%d|r key=%s unit=%s srcRel=%s parked=%s death=%s vis=%s live=%s pushed=[%s] pushOK=%s"):format(
                sn, safeTxt(s.key), safeTxt(unit),
                tostring(s._idGateSourceRelative or false),
                tostring(s.parked or false),
                tostring(s._deathLatched or false),
                tostring(s._visLatched or false),



                safeTxt(s.liveFilter), safeTxt(s._pushedFilter), tostring(s._pushOK)))
        end
    end
    if sn > CAP then
        o:Line(("… slots capped at %d lines"):format(CAP), "NEUTRAL")
    end
    o:Section("Summary")
    o:Field("handles", n, n > 0 and "GOOD" or "NEUTRAL")
    o:Field("slots", sn, sn > 0 and "GOOD" or "NEUTRAL")
    local nDead, nVis = 0, 0
    for _ in pairs(AuraContainer._deathLatchedUnits or {}) do nDead = nDead + 1 end
    for _ in pairs(AuraContainer._invisibleUnits or {}) do nVis = nVis + 1 end
    o:Field("units death-latched", nDead, "NEUTRAL")
    o:Field("units visibility-latched", nVis, "NEUTRAL")



    if C_Secrets and C_Secrets.ShouldAurasBeSecret then
        local okS, secret = pcall(C_Secrets.ShouldAurasBeSecret)
        o:Field("auras secret", okS and tostring(secret) or "ERR", "NEUTRAL")
    end
    o:Field("test mode", AuraContainer._testMode or false, "NEUTRAL")








    do
        local total, live, parked, latched, flagged = 0, 0, 0, 0, 0
        local byOwner = {}
        for h in pairs(AuraContainer._slotHandles or {}) do
            total = total + 1
            local visDark = AuraContainer._slotVisDark(h)
            local dark = h.parked or h._deathLatched or visDark
            if h.parked then parked = parked + 1 end
            if h._deathLatched or visDark then latched = latched + 1 end
            if not dark then live = live + 1 end
            local ow = h.owner
            if ow then byOwner[ow] = (byOwner[ow] or 0) + 1 end
            local why






            if h._pushOK == false then
                why = "last filter push REFUSED and not yet replayed"
            end









            if not why then
                local cc = h.owner and h.owner.container
                if cc and cc.IsAuraSlotEnabled then
                    local okRead, isEnabled = pcall(cc.IsAuraSlotEnabled, cc, h.key)
                    local secretEn = issecretvalue and issecretvalue(isEnabled) or false
                    if okRead and not secretEn then
                        if dark and isEnabled then
                            why = "believed dark but the engine slot is ENABLED"
                        elseif (not dark) and (not isEnabled) then
                            why = "believed LIVE but the engine slot is DISABLED (stuck dark)"
                        end
                    end
                end
            end
            if why then
                flagged = flagged + 1
                o:Line(("slot %s [%s]: %s%s"):format(tostring(h.key),
                    tostring(ow and ow.unit), why,
                    h._pendingTuning and " (replay queued)" or ""), "BAD")
            end
        end
        local worst, worstN = nil, 0
        local owners = 0
        for ow, n in pairs(byOwner) do
            owners = owners + 1
            if n > worstN then worst, worstN = ow, n end
        end
        o:Section(("Slot audit — %d slots on %d owners: %d live, %d parked, %d death-latched, %d flagged")
            :format(total, owners, live, parked, latched, flagged))
        if worst and worstN >= 24 then
            o:Line(("owner %s holds %d slots — structural-edit minting (Frame Level / animation"
                .. " sliders); permanent until /reload"):format(tostring(worst.unit), worstN), "WARN")
        end
        if flagged == 0 and total > 0 then
            o:Line("every dark slot has both locks pushed and recorded", "GOOD")
        end
    end


    local trail = AuraContainer._gateTrail or {}
    local nT = #trail
    if nT > 0 then
        local first = math.max(1, nT - 14)
        o:Section(("Gate trail — last %d of %d lines (always on)"):format(nT - first + 1, nT))
        for i = first, nT do print("    " .. safeTxt(trail[i])) end
    else
        o:Section("Gate trail — empty (no latch transitions this session)")
    end
    o:Siblings("idgate")
end













function AuraContainer.ToggleOwnPreview()
    AuraContainer._ownTestPreview = not AuraContainer._ownTestPreview or nil
    local n = 0
    for h in pairs(AuraContainer._handles or {}) do


        if h.builtInTestMode or AuraContainer._testMode or h._previewFrame then
            n = n + 1
            pcall(function() h:_rebuild() end)
        end
    end
    DF:Say(("Own-frame preview %s — %d test container(s) rebuilt. %s"):format(
        AuraContainer._ownTestPreview and "ON" or "OFF", n,
        AuraContainer._ownTestPreview
            and "Our own frames; the global sample provider is never switched."
            or "Engine route: per-slot groups + the GLOBAL provider switch (other addons will show sample icons)."))
end

function AuraContainer.ToggleBadgeParkDebug()
    AuraContainer._badgeParkDebug = not AuraContainer._badgeParkDebug or nil
    local n = 0
    for h in pairs(AuraContainer._handles or {}) do
        if h.config and h.config.mode == "missing" then
            n = n + 1
            pcall(function() h:_rebuild() end)
        end
    end
    DF:Say(("Badge park %s — %d missing container(s) rebuilt, push is %s while on"):format(
        AuraContainer._badgeParkDebug and "ON" or "OFF", n,
        AuraContainer._badgeParkDebug and "DISABLED (badge stays visible even when the buff is present)" or "restored"))
end







function AuraContainer.DebugDumpPP()
    local _, physH = GetPhysicalScreenSize()
    local uiEff = UIParent:GetEffectiveScale()
    local o = DF:Out("Pixel Push")
    o:Section("Screen")
    o:Field("physical height", physH, "NEUTRAL")
    o:Field("UIParent scale", ("%.4f"):format(uiEff), "NEUTRAL")
    o:Field("1px", ("%.4f UIParent units"):format((768 / physH) / uiEff), "NEUTRAL")
    local function frac(v, ppu)
        local p = v * ppu
        return p - math.floor(p + 0.5)
    end
    local function row(label, fr)
        if not fr then print("      " .. label .. ": nil") return end
        local ok, l, b, w, h, eff = pcall(function()
            return fr:GetLeft(), fr:GetBottom(), fr:GetWidth(), fr:GetHeight(), fr:GetEffectiveScale()
        end)
        if not ok then print("      " .. label .. ": forbidden (getter threw)") return end



        if issecretvalue then
            local sec = {}
            if issecretvalue(l) then sec[#sec + 1] = "L" end
            if issecretvalue(b) then sec[#sec + 1] = "B" end
            if issecretvalue(w) then sec[#sec + 1] = "W" end
            if issecretvalue(h) then sec[#sec + 1] = "H" end
            if issecretvalue(eff) then sec[#sec + 1] = "eff" end
            if #sec > 0 then
                print(("      %s: SECRET rect components (%s)"):format(label, table.concat(sec, ",")))
                return
            end
        end
        if not (l and b and w and h and eff) then print("      " .. label .. ": no rect (unlaid)") return end
        local ppu = eff * physH / 768
        print(("      %s: eff=%.4f  physW=%.2f physH=%.2f | frac L=%+.3f B=%+.3f R=%+.3f T=%+.3f"):format(
            label, eff, w * ppu, h * ppu,
            frac(l, ppu), frac(b, ppu), frac(l + w, ppu), frac(b + h, ppu)))
    end
    local n = 0
    for h in pairs(AuraContainer._handles or {}) do
        local cfg = h.config
        if cfg and cfg.mode ~= "overlay" and not cfg.parentDrivenVisibility
            and h.frame and h.frame.IsVisible and h.frame:IsVisible() then
            n = n + 1
            if n > 12 then print("  " .. DF.OUT.NEUTRAL .. "… capped at 12 handles|r") break end
            local L = cfg.layout or {}
            print(("  " .. DF.OUT.SECTION .. "%d|r mode=%s unit=%s pp=%s layoutScale=%s anchor=%s quantized=%s"):format(
                n, tostring(cfg.mode), tostring(cfg.unit), tostring(h._pp),
                tostring(L.scale), tostring(L.anchor), tostring(L._ppQuantized)))
            local d = h._ppDbg
            if d then
                print(("      pin: %s -> frame %s  px=%.3f py=%.3f snapResolved=%s"):format(
                    tostring(d.pin), tostring(d.anchor), d.px or 0, d.py or 0, tostring(d.resolved)))
            end




            local st = cfg.style or {}
            local bs = st.border and st.border.spec
            print(("      baked: cacheAt=%s now=%s | iconInset=%s borderSize=%s qSize=%s"):format(
                tostring(h._ppCacheAt), tostring((DF.GetPixelScale and DF:GetPixelScale()) or "?"),
                tostring(st.icon and st.icon.inset),
                tostring(bs and bs.size or (st.border and "db-path" or "none")),
                tostring(L.size or L.sizeX)))
            if cfg.mode == "missing" and cfg.badge then


                print(("      missing: badge=%sx%s spill=%s"):format(
                    tostring(cfg.badge.w), tostring(cfg.badge.h), tostring(cfg.badge.spill or 0)))
            end
            row("host  ", h.frame:GetParent())
            row("window", h.frame)
            row("contnr", h.backend and h.backend.container)
            local b1 = (cfg.mode == "missing") and h.badge or (h.buttons and h.buttons[1])
            row((cfg.mode == "missing") and "badge " or "button", b1)
            local bw = b1 and (b1.dfBorder or b1.dfADBorder)
            if bw then
                row("border", bw)
                if bw.top then row("b.top ", bw.top) end
                if bw.left then row("b.left", bw.left) end
            end
        end
    end
    if n == 0 then print("  " .. DF.OUT.NEUTRAL .. "no visible row or missing containers found|r") end
end

function AuraContainer.StylePreviewSlot(slot, config)
    styleButton_regions(slot, config)
end

















function AuraContainer.PinLayoutBox(box, anchorFrame, layout, pp)
    if not (box and anchorFrame and type(layout) == "table") then return false end
    local pinPoint, anchor, px, py, scale = AuraContainer.ResolveLayoutPin(anchorFrame, layout, pp)
    if not pinPoint then return false end
    return (pcall(function()
        box:SetScale(scale)
        box:ClearAllPoints()
        box:SetPoint(pinPoint, anchorFrame, anchor, px, py)
    end))
end





function AuraContainer.ResolveLayoutPin(anchorFrame, layout, pp)
    if not (anchorFrame and type(layout) == "table") then return nil end
    local G, px, py, scale = resolveLayoutPin(layout, anchorFrame, pp)
    return G.pinPoint, G.anchor, px, py, scale
end





function AuraContainer.FlowSlots(box, anchorFrame, slots, count, config, pp)
    if type(config) ~= "table" then return false end
    return flowSlotsIntoBox(box, anchorFrame, slots, count, config, pp)
end

function AuraContainer.PaintPreviewSlot(slot, config, index, sharedDur)







    if sharedDur then slot._dfTestDurObj = sharedDur end


    Handle._paintTestSlot({ config = config }, slot, index or 1)
end



















local TEST_DISPEL_CLASH = {
    MAGE    = "Magic",
    WARLOCK = "Curse",
}

function DF:GetTestDebuffDispelType(unitToken, count, class)
    local pool = DF.TestData and DF.TestData.debuffs
    if not (pool and #pool > 0) then return nil end
    local cfg = { unit = unitToken }
    local n = math.max(1, math.min(tonumber(count) or 1, #pool))
    local off = testPoolOffset(cfg, #pool, n)

    local types
    for i = 1, n do
        local e = pool[((off + i - 1) % #pool) + 1]
        if e and e.debuffType then types = types or {}; types[#types + 1] = e.debuffType end
    end
    if not types then return nil end













    local u = tostring(unitToken or "")
    local seed = tonumber(u:match("(%d+)$")) or 0



    local clash = class and TEST_DISPEL_CLASH[class]
    if clash and #types > 1 then
        local keep
        for i = 1, #types do
            if types[i] ~= clash then keep = keep or {}; keep[#keep + 1] = types[i] end
        end
        if keep then types = keep end
    end
    return types[(math.floor((seed * 3 + off) / 2) % #types) + 1]
end
