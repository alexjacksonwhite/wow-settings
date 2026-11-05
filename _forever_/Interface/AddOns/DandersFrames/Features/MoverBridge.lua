local addonName, DF = ...













local Mover = LibStub and LibStub("DandersMover-1.0", true)
if not Mover then return end

local L = DF.L
local UIParent, hooksecurefunc = UIParent, hooksecurefunc
local pcall, geterrorhandler, ipairs, wipe = pcall, geterrorhandler, ipairs, wipe
local max, min, format = math.max, math.min, string.format
local IsInRaid, CreateFrame, C_Timer = IsInRaid, CreateFrame, C_Timer
local InCombatLockdown = InCombatLockdown

local ADDON_KEY = "DandersFrames"



local keyForSet





local debugprofilestop = debugprofilestop
local function perfStart()
    return DF.DebugActive and DF:DebugActive("PERF") and debugprofilestop() or nil
end
local function perfLog(t0, label)
    if t0 then DF:Debug("PERF", "%s %.1fms", label, debugprofilestop() - t0) end
end

local Bridge = { claimed = {} }
DF.MoverBridge = Bridge




Bridge.requestedScope = nil

function Bridge:RequestScope(scope)
    self.requestedScope = (scope == "raid") and "raid" or "party"
end








function Bridge:IsScopeRelevant(scope)
    scope = (scope == "raid") and "raid" or "party"
    if self.requestedScope == scope then return true end
    if self.claimed[scope] then return true end
    if DF.IsTestModeActive and DF:IsTestModeActive(scope) then return true end
    return (scope == "raid") == (IsInRaid() and true or false)
end













function Bridge:SessionFilter(scope)
    scope = (scope == "raid") and "raid" or "party"
    local candidates = { scope }
    local pf = DF.PinnedFrames
    if pf and pf.GetSetForMode then
        for i = 1, (pf.MAX_SETS or 0) do
            local set = pf:GetSetForMode(i, scope == "raid")
            if set and set.enabled then

                local key = keyForSet(scope, i)
                if key then candidates[#candidates + 1] = key end
            end
        end
    end
    if scope == "party" then
        local db = DF.GetPersonalTargetedDB and DF:GetPersonalTargetedDB() or DF:GetDB()
        if db and db.personalTargetedSpellEnabled then candidates[#candidates + 1] = "personalTargeted" end
        local pdb = DF:GetDB("party")
        if pdb and pdb.targetedListEnabled then candidates[#candidates + 1] = "targetedList" end
    end
    local keys = {}
    for _, key in ipairs(candidates) do
        if Mover:IsEnabled(ADDON_KEY, key) then keys[#keys + 1] = key end
    end
    return { addon = ADDON_KEY, keys = keys }
end
















local function frameRect(f)
    if not f or not f.IsShown or not f:IsShown() then return nil end
    local cx, cy = f:GetCenter()
    if not cx then return nil end
    local w, h = f:GetSize()
    if not w or w <= 0 or h <= 0 then return nil end
    local ratio = f:GetEffectiveScale() / UIParent:GetEffectiveScale()
    local ux, uy = UIParent:GetCenter()
    return cx * ratio - ux, cy * ratio - uy, w * ratio, h * ratio
end

local function union(acc, f)
    local cx, cy, w, h = frameRect(f)
    if not cx then return acc end
    local l, r, b, t = cx - w / 2, cx + w / 2, cy - h / 2, cy + h / 2
    if not acc then return { l = l, r = r, b = b, t = t } end
    acc.l, acc.r = min(acc.l, l), max(acc.r, r)
    acc.b, acc.t = min(acc.b, b), max(acc.t, t)
    return acc
end





function DF:GetPartyVisibleRect()
    local acc
    if DF.IsTestModeActive and DF:IsTestModeActive("party") and DF.testPartyFrames then
        for i = 0, 4 do acc = union(acc, DF.testPartyFrames[i]) end
    end
    if not acc and DF.partyHeader then
        for i = 1, 5 do acc = union(acc, DF.partyHeader:GetAttribute("child" .. i)) end
    end
    if not acc then return nil end
    return { x = (acc.l + acc.r) / 2, y = (acc.b + acc.t) / 2,
             w = acc.r - acc.l,       h = acc.t - acc.b }
end







local function partyRect()
    return DF:GetPartyVisibleRect()
end
























local uL, uR, uB, uT

local function unionAdd(f)
    if not f or not f.IsVisible or not f:IsVisible() then return end
    local cx, cy, w, h = frameRect(f)
    if not cx then return end
    local l, r, b, t = cx - w / 2, cx + w / 2, cy - h / 2, cy + h / 2
    if uL == nil then
        uL, uR, uB, uT = l, r, b, t
    else
        if l < uL then uL = l end
        if r > uR then uR = r end
        if b < uB then uB = b end
        if t > uT then uT = t end
    end
end



local RAID_UNIT = {}
for i = 1, 40 do RAID_UNIT[i] = "raid" .. i end



local function activeRaidContainer()
    local test = DF.testRaidContainer
    if DF.IsTestModeActive and DF:IsTestModeActive("raid") and test and test:IsShown() then
        return test, true
    end
    return DF.raidContainer, false
end

function DF:GetRaidVisibleRect()
    local _, inTest = activeRaidContainer()
    uL = nil
    if inTest then
        local pool = DF.testRaidFrames
        if pool then for i = 1, 40 do unionAdd(pool[i]) end end
    else
        local map = DF.unitFrameMap
        if map then for i = 1, 40 do unionAdd(map[RAID_UNIT[i]]) end end
    end
    if uL == nil then return nil end
    return { x = (uL + uR) / 2, y = (uB + uT) / 2, w = uR - uL, h = uT - uB }
end

local function raidRect()
    return DF:GetRaidVisibleRect()
end















local POINT_H = { LEFT = -1, RIGHT = 1, TOPLEFT = -1, BOTTOMLEFT = -1, TOPRIGHT = 1, BOTTOMRIGHT = 1 }
local POINT_V = { TOP = 1, BOTTOM = -1, TOPLEFT = 1, TOPRIGHT = 1, BOTTOMLEFT = -1, BOTTOMRIGHT = -1 }

local function containerOffset(container, vis, pos, shiftX, shiftY)
    if not vis or not container or not container:IsShown() then return nil end
    local ccx, ccy, cw, ch = frameRect(container)
    if not ccx then return nil end
    local point = pos.point or "CENTER"
    local x, y = pos.x or 0, pos.y or 0

    local px = x + shiftX - (POINT_H[point] or 0) * cw / 2
    local py = y + shiftY - (POINT_V[point] or 0) * ch / 2
    return (vis.x - ccx) + (px - x), (vis.y - ccy) + (py - y)
end



local function raidAnchorShift()
    local dx, dy = 0, 0
    if DF.ComputeRaidContainerCompensation then
        local cx, cy = DF:ComputeRaidContainerCompensation()
        dx, dy = dx + (cx or 0), dy + (cy or 0)
    end
    if DF.ComputeRaidMainGroupAnchorOffset then
        local ax, ay = DF:ComputeRaidMainGroupAnchorOffset()
        dx, dy = dx + (ax or 0), dy + (ay or 0)
    end
    return dx, dy
end

local function raidVisibleOffset(pos)
    local container = activeRaidContainer()
    local sx, sy = raidAnchorShift()
    return containerOffset(container, DF:GetRaidVisibleRect(), pos, sx, sy)
end



local function partyVisibleOffset(pos)
    local container = DF.container
    if DF.IsTestModeActive and DF:IsTestModeActive("party") and DF.testPartyContainer
        and DF.testPartyContainer:IsShown() then
        container = DF.testPartyContainer
    end
    return containerOffset(container, DF:GetPartyVisibleRect(), pos, 0, 0)
end








local refreshing = false

local function guarded(fn)
    return function()
        if refreshing then return end
        refreshing = true
        local ok, err = pcall(fn)
        refreshing = false
        if not ok then geterrorhandler()(err) end
    end
end

















local function openOptionsPage(mode, pageId)
    local tTotal = perfStart()
    if not (DF.EnsureOptionsLoaded and DF:EnsureOptionsLoaded()) then return end
    perfLog(tTotal, "openOptionsPage: EnsureOptionsLoaded")
    if not (DF.GUIFrame and DF.GUIFrame:IsShown()) then
        local t = perfStart()
        DF:ToggleGUI()
        perfLog(t, "openOptionsPage: ToggleGUI (window build/show + page refresh)")
    end
    local GUI = DF.GUI
    if not (GUI and DF.GUIFrame and DF.GUIFrame:IsShown()) then return end




    if mode and GUI.SelectedMode ~= mode then
        local btn = (mode == "raid") and GUI.RaidButton or GUI.PartyButton
        if btn and btn.Click then
            local t = perfStart()

            GUI._moverOwnedClick = true
            local okClick, err = pcall(btn.Click, btn)
            GUI._moverOwnedClick = nil
            if not okClick then geterrorhandler()(err) end
            perfLog(t, "openOptionsPage: mode button Click (page rebuild)")
        end
    end
    if GUI.SelectTab then
        local t = perfStart()
        GUI.SelectTab(pageId)
        perfLog(t, "openOptionsPage: SelectTab")
    end
    perfLog(tTotal, "openOptionsPage total")
end




local function registerElements()
    Mover:RegisterAddon(ADDON_KEY, {
        title = "DandersFrames",
        icon  = "Interface\\AddOns\\DandersFrames\\Media\\DF_Icon",
    })

    Mover:Register(ADDON_KEY, "party", {
        title     = L["Party Frames"],
        getFrame  = function() return DF.container end,
        getPos    = function() return DF:GetPositionRecord("party") end,
        onChanged = function(pos)
            DF:SetPositionRecord("party", pos)
            DF:UpdateContainerPosition()
        end,
        default   = { point = "CENTER", x = 0, y = -325 },



        secure    = true,





        getSize   = function()
            local w, h = DF.container:GetSize()
            local s = (DF:GetDB().frameScale or 1)
            return w * s, h * s
        end,
        getRect   = partyRect,
        visibleOffset = partyVisibleOffset,
        group     = L["Party"],
        isRelevant = function() return Bridge:IsScopeRelevant("party") end,
        openSettings = function() openOptionsPage("party", "general_frame") end,
        twin      = ADDON_KEY .. ":raid",
    })

    Mover:Register(ADDON_KEY, "raid", {
        title     = L["Raid Frames"],
        getFrame  = function() return DF.raidContainer end,
        getPos    = function() return DF:GetPositionRecord("raid") end,



        onChanged = function(pos, reason)
            DF:SetPositionRecord("raid", pos, nil, reason)
            DF:UpdateRaidContainerPosition()
        end,
        default   = { point = "CENTER", x = -6.666610717773438, y = -25 },
        secure    = true,
        getRect   = raidRect,
        visibleOffset = raidVisibleOffset,
        group     = L["Raid"],
        isRelevant = function() return Bridge:IsScopeRelevant("raid") end,
        openSettings = function() openOptionsPage("raid", "general_frame") end,
        twin      = ADDON_KEY .. ":party",
    })





    Mover:RegisterAnchorTarget(ADDON_KEY, "group", {
        title    = L["Group Frames"],
        group    = L["Party"],
        getFrame = function() return IsInRaid() and DF.raidContainer or DF.container end,
        getRect  = function() return IsInRaid() and raidRect() or partyRect() end,
    })






    Mover:Register(ADDON_KEY, "personalTargeted", {
        title     = L["Personal Targeted"],
        group     = L["Targeted Spells"],
        getFrame  = function() return _G.DandersFramesPersonalTargetedSpells end,
        getPos    = function() return DF:GetPositionRecord("personal") end,
        onChanged = function(pos, reason)
            DF:SetPositionRecord("personal", pos, "DandersMover", reason)
            if DF.UpdatePersonalTargetedSpellsPosition then DF:UpdatePersonalTargetedSpellsPosition() end
        end,
        default   = { point = "CENTER", x = 0, y = -150 },
        getSize   = function() if DF.GetPersonalTargetedSize then return DF:GetPersonalTargetedSize() end end,
        getRect   = function() if DF.GetPersonalTargetedRect then return DF:GetPersonalTargetedRect() end end,
        isRelevant = function()
            local db = DF.GetPersonalTargetedDB and DF:GetPersonalTargetedDB() or DF:GetDB()
            return db and db.personalTargetedSpellEnabled and true or false
        end,
        openSettings = function() openOptionsPage("party", "indicators_personal_targeted") end,
    })

    Mover:Register(ADDON_KEY, "targetedList", {
        title     = L["Targeted List"],
        group     = L["Targeted Spells"],
        getFrame  = function() return _G.DandersFramesTargetedListContainer end,
        getPos    = function() return DF:GetPositionRecord("targetedList") end,
        onChanged = function(pos)
            DF:SetPositionRecord("targetedList", pos, "DandersMover")
            if DF.UpdateTargetedListLayout then DF:UpdateTargetedListLayout() end
        end,
        default   = { point = "CENTER", x = 0, y = -10 },
        getSize   = function() if DF.GetTargetedListSize then return DF:GetTargetedListSize() end end,
        getRect   = function() if DF.GetTargetedListRect then return DF:GetTargetedListRect() end end,
        isRelevant = function()
            local db = DF:GetDB("party")
            return Bridge:IsScopeRelevant("party") and db and db.targetedListEnabled and true or false
        end,
        openSettings = function() openOptionsPage("party", "indicators_targetedlist") end,
    })
end





















local PINNED_KEY = { party = "party.pinned.", raid = "raid.pinned." }




function keyForSet(mode, i)
    local pf = DF.PinnedFrames
    local uid = pf and pf.EnsureSetUid and pf:EnsureSetUid(i, mode)
    return uid and (PINNED_KEY[mode] .. uid) or nil
end

local function pinnedDefault(mode, i)
    local defaults = (mode == "raid") and DF.RaidDefaults or DF.PartyDefaults
    local set = defaults and defaults.pinnedFrames and defaults.pinnedFrames.sets and defaults.pinnedFrames.sets[i]
    if set and set.position then
        return { point = set.position.point or "CENTER", x = set.position.x or 0, y = set.position.y or 0 }
    end

    return { point = "CENTER", x = 0, y = 250 - (i - 1) * 130 }
end









local function pinnedTitle(mode, i)
    local isRaid = (mode == "raid")
    local title = format(isRaid and L["Raid Pinned %d"] or L["Party Pinned %d"], i)
    local pf = DF.PinnedFrames
    local set = pf and pf.GetSetForMode and pf:GetSetForMode(i, isRaid)
    local name = set and set.name
    if name and name ~= "" and name ~= ("Pinned " .. i) and name ~= format(L["Pinned %d"], i) then
        return title .. " — " .. name
    end
    return title
end

local function pinnedDef(mode, i)
    local isRaid = (mode == "raid")



    local otherMode = isRaid and "party" or "raid"
    local pf = DF.PinnedFrames
    local twinKey = (pf and pf.GetSetForMode and pf:GetSetForMode(i, not isRaid))
        and keyForSet(otherMode, i) or nil
    return {
        title     = pinnedTitle(mode, i),
        group     = isRaid and L["Raid"] or L["Party"],
        getFrame  = function()
            local pf = DF.PinnedFrames
            return pf and pf.GetContainerForMode and pf:GetContainerForMode(i, isRaid) or nil
        end,
        getRect   = function()
            local pf = DF.PinnedFrames
            return pf and pf.GetContainerRect and pf:GetContainerRect(i, isRaid) or nil
        end,
        getPos    = function()
            local pf = DF.PinnedFrames
            local rec = pf and pf.GetPositionRecord and pf:GetPositionRecord(i, isRaid)


            return rec or { point = "CENTER", x = 0, y = 0 }
        end,
        onChanged = function(pos, reason)
            local pf = DF.PinnedFrames
            if pf and pf.CommitSetPosition then pf:CommitSetPosition(i, isRaid, pos, reason) end
        end,
        default   = pinnedDefault(mode, i),
        secure    = true,
        pointLocked = true,
        isRelevant = function()
            if not Bridge:IsScopeRelevant(mode) then return false end
            local pf = DF.PinnedFrames
            local set = pf and pf.GetSetForMode and pf:GetSetForMode(i, isRaid)
            return (set and set.enabled) and true or false
        end,
        openSettings = function() openOptionsPage(mode, "general_pinnedframes") end,
        twin      = twinKey and (ADDON_KEY .. ":" .. twinKey) or nil,
    }
end




Bridge.pinnedKeys = { party = {}, raid = {} }




function Bridge:RefreshPinnedElements(mode)
    mode = (mode == "raid") and "raid" or "party"
    local tracked = self.pinnedKeys[mode]
    for _, key in ipairs(tracked) do Mover:Unregister(ADDON_KEY, key) end
    wipe(tracked)
    local pf = DF.PinnedFrames
    if not (pf and pf.GetSetForMode) then return end
    for i = 1, (pf.MAX_SETS or 4) do
        if pf:GetSetForMode(i, mode == "raid") then
            local key = keyForSet(mode, i)
            if key then
                Mover:Register(ADDON_KEY, key, pinnedDef(mode, i))
                tracked[#tracked + 1] = key
            end
        end
    end
end

local function refreshAllPinned()
    Bridge:RefreshPinnedElements("party")
    Bridge:RefreshPinnedElements("raid")
end








local function applyPinned(scope)
    for _, key in ipairs(Bridge.pinnedKeys[(scope == "raid") and "raid" or "party"]) do
        Mover:Apply(ADDON_KEY, key)
    end
end









local SCOPE_LOCK_KEY = { party = "locked", raid = "raidLocked" }

local function scopeDB(scope)
    return (scope == "raid") and DF:GetRaidDB() or DF:GetDB()
end

local function claimScope(scope)
    local db = scopeDB(scope)
    if not db then return end
    local key = SCOPE_LOCK_KEY[scope]

    if db[key] == false then return end
    db[key] = false
    Bridge.claimed[scope] = true
    if DF.SetTestModeOwner then
        DF:SetTestModeOwner(scope, "unlock", true, true)
    end
end

local function releaseScope(scope)
    if not Bridge.claimed[scope] then return end
    Bridge.claimed[scope] = nil
    local db = scopeDB(scope)
    if db then db[SCOPE_LOCK_KEY[scope]] = true end
    if DF.SetTestModeOwner then
        DF:SetTestModeOwner(scope, "unlock", false, true)
    end
end

local function syncLockButtons()
    if not DF.GUI then return end
    if DF.GUI.UpdateLockButtonState then DF.GUI.UpdateLockButtonState() end
    if DF.GUI.UpdateTestButtonState then DF.GUI.UpdateTestButtonState() end
end










local LAYOUT_POSITION_KEYS = {
    "raidAnchorX", "raidAnchorY", "position",
    "personalTargetedSpellX", "personalTargetedSpellY", "personalTargetedPosition",
}

local function copyValue(v)
    if type(v) == "table" then return DF:DeepCopy(v) end
    return v
end

local function captureLayoutPosition()
    Bridge.layoutPosSnap = nil
    local apu = DF.AutoProfilesUI
    local p = apu and apu.activeRuntimeProfile
    if not p or (apu.IsEditing and apu:IsEditing()) then return end
    local o = p.overrides or {}
    local snap = { profile = p, values = {} }
    for _, key in ipairs(LAYOUT_POSITION_KEYS) do snap.values[key] = copyValue(o[key]) end
    Bridge.layoutPosSnap = snap
end

local function restoreLayoutPosition()
    local snap = Bridge.layoutPosSnap
    Bridge.layoutPosSnap = nil
    local apu = DF.AutoProfilesUI
    if not (snap and apu and apu.activeRuntimeProfile == snap.profile) then return end
    local p = snap.profile
    p.overrides = p.overrides or {}
    local ov = DF.raidOverrides
    for _, key in ipairs(LAYOUT_POSITION_KEYS) do
        local v = snap.values[key]
        p.overrides[key] = copyValue(v)


        if ov then ov[key] = copyValue(v) end
    end
    if DF.UpdateRaidContainerPosition then DF:UpdateRaidContainerPosition() end
    if DF.UpdatePersonalTargetedSpellsPosition then DF:UpdatePersonalTargetedSpellsPosition() end
end

Mover.RegisterCallback(Bridge, "Discarded", function() guarded(restoreLayoutPosition)() end)
Mover.RegisterCallback(Bridge, "Saved", function() Bridge.layoutPosSnap = nil end)

Mover.RegisterCallback(Bridge, "Unlocked", function()
    local tTotal = perfStart()
    captureLayoutPosition()








    if DF.GUIFrame and DF.GUIFrame:IsShown() then
        Bridge.closedGUIPage = DF.GUI and DF.GUI.CurrentPageName or nil
        Bridge.closedGUIMode = DF.GUI and DF.GUI.SelectedMode or nil




        DF._guiHiddenForMoverSession = true
        DF.GUIFrame:Hide()
        DF._guiHiddenForMoverSession = nil
    end



    if DF.EnsureOptionsLoaded then
        local t = perfStart()
        DF:EnsureOptionsLoaded()
        perfLog(t, "Unlocked: EnsureOptionsLoaded")
    end


    local scope = Bridge.requestedScope or (IsInRaid() and "raid" or "party")
    Bridge.requestedScope = nil




    if #Bridge:SessionFilter(scope).keys > 0 then



        local t = perfStart()
        claimScope(scope)
        perfLog(t, "Unlocked: claimScope (test frames up)")
    end
    syncLockButtons()




    if DF.UpdatePermanentMoverVisibility and not InCombatLockdown() then
        DF:UpdatePermanentMoverVisibility()
    end

    C_Timer.After(0, function()
        if Mover:IsUnlocked() then guarded(function() applyPinned(scope) end)() end


        if Bridge.RequestUnitTargetRefresh then Bridge:RequestUnitTargetRefresh() end
    end)
    perfLog(tTotal, "Unlocked callback total")
end)






function Bridge:IsSessionActive()
    return Mover and Mover:IsUnlocked() or false
end

function Bridge:EndSessionThen(fn)
    if not self:IsSessionActive() then fn() return end
    self.closedGUIPage, self.closedGUIMode = nil, nil
    local answered = false
    Mover:Lock(function(ended)
        answered = true
        if ended then fn() end
    end)


    if not answered and not self:IsSessionActive() then fn() end
end

Mover.RegisterCallback(Bridge, "Locked", function()
    local tTotal = perfStart()



    local t = perfStart()
    releaseScope("party")
    releaseScope("raid")
    perfLog(t, "Locked: releaseScope both (test frames down)")
    syncLockButtons()


    if Bridge.RequestUnitTargetRefresh then Bridge:RequestUnitTargetRefresh() end




    if DF.UpdatePermanentMoverVisibility and not InCombatLockdown() then
        DF:UpdatePermanentMoverVisibility()
    end




    if DF.raidLayoutEditUnlock then
        DF.raidLayoutEditUnlock = nil
        local apu = DF.AutoProfilesUI
        if apu and apu.IsEditing and apu:IsEditing() then apu:ExitEditing() end
    end






    local page, mode = Bridge.closedGUIPage, Bridge.closedGUIMode
    Bridge.closedGUIPage, Bridge.closedGUIMode = nil, nil
    if not page then return end





    if InCombatLockdown() then
        local waiter = CreateFrame("Frame")
        waiter:RegisterEvent("PLAYER_REGEN_ENABLED")
        waiter:SetScript("OnEvent", function(self)
            self:UnregisterAllEvents()
            openOptionsPage(mode, page)
        end)
    else





        C_Timer.After(0, function()



            if Mover:IsUnlocked() then return end
            openOptionsPage(mode, page)
        end)
    end
    perfLog(tTotal, "Locked callback total")
end)




local function refreshGroup() Mover:RefreshAnchorTarget(ADDON_KEY, "group") end





local function refreshSubTargets(scope)
    if Bridge.SubTargetKeys then Mover:RefreshAnchorTargets(ADDON_KEY, Bridge:SubTargetKeys(scope)) end
end
local function refreshParty()
    Mover:RefreshAnchorTarget(ADDON_KEY, "party"); refreshGroup(); refreshSubTargets("party")
end
local function refreshRaid()
    Mover:RefreshAnchorTarget(ADDON_KEY, "raid");  refreshGroup(); refreshSubTargets("raid")
end
local function applyBoth()
    Mover:Apply(ADDON_KEY, "party")
    Mover:Apply(ADDON_KEY, "raid")
    Mover:Apply(ADDON_KEY, "personalTargeted")
    Mover:Apply(ADDON_KEY, "targetedList")
end












































local layoutKeys = {}

local function appendKeys(src)
    if not src then return end
    for _, key in ipairs(src) do layoutKeys[#layoutKeys + 1] = key end
end









local function collectLayoutKeys()
    wipe(layoutKeys)
    layoutKeys[1], layoutKeys[2], layoutKeys[3] = "party", "raid", "group"
    appendKeys(Bridge.pinnedKeys.party)
    appendKeys(Bridge.pinnedKeys.raid)
    if Bridge.SubTargetKeys then
        appendKeys(Bridge:SubTargetKeys("party"))
        appendKeys(Bridge:SubTargetKeys("raid"))
    end
    return layoutKeys
end

local function resolveAfterLayout()




    local moved = Mover:RefreshMovedTargets(ADDON_KEY, collectLayoutKeys())
    if moved > 0 then
        DF:Debug("LAYOUT", "MoverBridge: %d anchor target(s) changed size/position after a layout apply", moved)
    end
end



local guardedResolve = guarded(resolveAfterLayout)
local resolvePending = false

local function onResolveTick()
    resolvePending = false
    guardedResolve()
end

local function requestResolve()
    if resolvePending then return end
    resolvePending = true
    C_Timer.After(0, onResolveTick)
end







local OPTIONS_ADDON = "DandersFrames_Options"
local PREVIEW_HOOKS = {
    "RefreshTestFramesWithLayout",
    "LightweightPositionPartyTestFrames",
    "LightweightPositionRaidTestFrames",
}



local function installPreviewHooks()
    if Bridge.previewHooked then return true end


    if not DF[PREVIEW_HOOKS[1]] then return false end
    Bridge.previewHooked = true
    for _, name in ipairs(PREVIEW_HOOKS) do
        if DF[name] then hooksecurefunc(DF, name, requestResolve) end
    end
    return true
end

local function installHooks()





    if Mover.RefreshMovedTargets then



        if DF.Apply and DF.Apply.AddPostDrain then
            DF.Apply:AddPostDrain(requestResolve)
        end



        if not installPreviewHooks() then
            local waiter = CreateFrame("Frame")
            waiter:RegisterEvent("ADDON_LOADED")
            waiter:SetScript("OnEvent", function(self, _, name)
                if name ~= OPTIONS_ADDON then return end
                self:UnregisterAllEvents()
                installPreviewHooks()
            end)
        end
    end


    hooksecurefunc(DF, "UpdateContainerPosition",     guarded(refreshParty))
    hooksecurefunc(DF, "UpdateRaidContainerPosition", guarded(refreshRaid))






    hooksecurefunc(DF, "UpdateRaidLayout_Now",        guarded(refreshRaid))
    hooksecurefunc(DF, "SyncRaidMoverToContainer",    guarded(refreshRaid))
    if DF.FlatRaidFrames then




        local sizeRefreshPending = false
        local refreshRaidGuarded = guarded(refreshRaid)
        hooksecurefunc(DF.FlatRaidFrames, "UpdateContainerSize", function()
            if sizeRefreshPending then return end
            sizeRefreshPending = true
            C_Timer.After(0, function()
                sizeRefreshPending = false
                refreshRaidGuarded()
            end)
        end)
    end


    hooksecurefunc(DF, "FullProfileRefresh", guarded(function()

        refreshAllPinned()
        applyBoth()
    end))








    if DF.PinnedFrames then
        hooksecurefunc(DF.PinnedFrames, "AddSet",    guarded(refreshAllPinned))
        hooksecurefunc(DF.PinnedFrames, "RemoveSet", guarded(refreshAllPinned))
    end


    if DF.UpdatePersonalTargetedSpellsPosition then
        hooksecurefunc(DF, "UpdatePersonalTargetedSpellsPosition",
            guarded(function() Mover:RefreshAnchorTarget(ADDON_KEY, "personalTargeted") end))
    end
    if DF.UpdateTargetedListLayout then
        hooksecurefunc(DF, "UpdateTargetedListLayout",
            guarded(function() Mover:RefreshAnchorTarget(ADDON_KEY, "targetedList") end))
    end
    if DF.AutoProfilesUI then




        hooksecurefunc(DF.AutoProfilesUI, "ApplyRuntimeProfile", guarded(applyBoth))
    end







    local rosterPending = false
    local roster = CreateFrame("Frame")
    roster:RegisterEvent("GROUP_ROSTER_UPDATE")
    roster:SetScript("OnEvent", function()
        if rosterPending then return end
        rosterPending = true
        C_Timer.After(0.1, function()
            rosterPending = false
            guarded(refreshGroup)()



            if Mover.RefreshMovedTargets then requestResolve() end




            if Bridge.RequestUnitTargetRefresh then Bridge:RequestUnitTargetRefresh() end
        end)
    end)
end







function Bridge:Init()
    if self.initialised then return end
    self.initialised = true
    registerElements()
    refreshAllPinned()


    if DF.MoverTargets then DF.MoverTargets:Init() end
    installHooks()



    guarded(applyBoth)()
    DF:Debug("LAYOUT", "MoverBridge: registered party + raid + pinned + targeted with DandersMover")
end
