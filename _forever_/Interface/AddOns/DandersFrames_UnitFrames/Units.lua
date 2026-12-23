local addonName, UF = ...





































local DF = DandersFrames
if not DF then return end

local pairs, ipairs, pcall = pairs, ipairs, pcall
local InCombatLockdown = InCombatLockdown

local Units = {}
UF.Units = Units


UF.TOT_INTERVAL = 0.25

local FRAME_NAMES = {
    player = "DandersUnitFramePlayer",
    target = "DandersUnitFrameTarget",
    targettarget = "DandersUnitFrameTargetTarget",
    focus = "DandersUnitFrameFocus",
    focustarget = "DandersUnitFrameFocusTarget",
    pet = "DandersUnitFramePet",

    boss = "DandersUnitFrameBoss",
}
Units.FRAME_NAMES = FRAME_NAMES


local WATCHED = { target = true, targettarget = true, focus = true, focustarget = true, pet = true, boss = true }

local POLLED = { targettarget = true, focustarget = true }

local RANGED = { target = true, targettarget = true, focus = true, focustarget = true, pet = true, boss = true }

local VEHICLE = { player = true, pet = true }
Units.WATCHED, Units.RANGED, Units.VEHICLE = WATCHED, RANGED, VEHICLE

local UNIT_EVENTS = {
    "UNIT_HEALTH", "UNIT_MAXHEALTH", "UNIT_MAX_HEALTH_MODIFIERS_CHANGED",
    "UNIT_POWER_UPDATE", "UNIT_MAXPOWER", "UNIT_DISPLAYPOWER",
    "UNIT_AURA", "UNIT_NAME_UPDATE", "UNIT_FACTION", "UNIT_FLAGS",
    "UNIT_LEVEL", "UNIT_CLASSIFICATION_CHANGED", "UNIT_CONNECTION",
    "UNIT_ABSORB_AMOUNT_CHANGED", "UNIT_HEAL_ABSORB_AMOUNT_CHANGED", "UNIT_HEAL_PREDICTION",
    "UNIT_THREAT_SITUATION_UPDATE",
}
local PLAYER_EVENTS = { "UNIT_ENTERED_VEHICLE", "UNIT_EXITED_VEHICLE", "PLAYER_FLAGS_CHANGED" }

local PET_EVENTS = { "UNIT_ENTERED_VEHICLE", "UNIT_EXITED_VEHICLE", "UNIT_PET" }

local BOSS_EVENTS = { "UNIT_TARGETABLE_CHANGED" }


function Units:EventsFor(unit)
    if POLLED[unit] then return {} end
    local list = {}
    for _, ev in ipairs(UNIT_EVENTS) do list[#list + 1] = ev end
    local extra = (unit == "player" and PLAYER_EVENTS) or (unit == "pet" and PET_EVENTS)
        or (unit == "boss" and BOSS_EVENTS) or nil
    for _, ev in ipairs(extra or {}) do list[#list + 1] = ev end
    return list
end


local VEHICLE_PAIR = { player = { "player", "vehicle" }, pet = { "pet", "player" } }

local function IsSecret(v)
    return issecretvalue ~= nil and issecretvalue(v) and true or false
end

local function TD(f, hint)
    if DF.UpdateTextDesigner then DF:UpdateTextDesigner(f, hint) end
end



local function Elements(method, f, ...)
    local E = UF.Elements
    if E then E:Call(method, f, ...) end
end




function Units:FullRefresh(f)
    if not f or not f.unit then return end
    if DF.FullFrameRefresh then DF:FullFrameRefresh(f) end
    TD(f, "all")
    if RANGED[f.dfUFUnit] and DF.UpdateRange then DF:UpdateRange(f) end
    Elements("Refresh", f)
end


function Units:QueueFullRefresh(f)
    if f.dfUFRefreshQueued then return end
    f.dfUFRefreshQueued = true
    C_Timer.After(0, function()
        f.dfUFRefreshQueued = nil
        if f:IsVisible() then Units:FullRefresh(f) end
    end)
end


function Units:RepaintValues(f)
    if DF.UpdateHealthFast then DF:UpdateHealthFast(f) end
    if DF.UpdatePower then DF:UpdatePower(f) end

    if UF.Rings and UF.Rings.FeedPower then
        UF.Rings:FeedPower(f)
        UF.Rings:FeedAmounts(f)
    end
    if DF.UpdateHealAbsorb then DF:UpdateHealAbsorb(f) end
    if DF.UpdateHealPrediction then DF:UpdateHealPrediction(f) end
    if DF.UpdateAbsorb then DF:UpdateAbsorb(f) end
    TD(f, "health")
    TD(f, "power")
end



local function DeferHealth(f)
    if f.dfUFHealthQueued then return end
    f.dfUFHealthQueued = true
    C_Timer.After(0, function()
        f.dfUFHealthQueued = nil
        if not f:IsVisible() then return end
        if DF.UpdateHealthFast then DF:UpdateHealthFast(f) end
        if DF.UpdateHealAbsorb then DF:UpdateHealAbsorb(f) end
        if DF.UpdateHealPrediction then DF:UpdateHealPrediction(f) end
        if DF.UpdateAbsorb then DF:UpdateAbsorb(f) end
        TD(f, "health")
    end)
end

local function Health(f)
    if DF.UpdateHealthFast then DF:UpdateHealthFast(f) end
    TD(f, "health")
end

local function Power(f)
    if DF.UpdatePower then DF:UpdatePower(f) end
    TD(f, "power")
end

local function Identity(f)

    if DF.UpdateUnitFrame then DF:UpdateUnitFrame(f) end
    TD(f, "all")
end

local HANDLERS = {
    UNIT_HEALTH = Health,
    UNIT_MAXHEALTH = function(f) Health(f); DeferHealth(f) end,
    UNIT_MAX_HEALTH_MODIFIERS_CHANGED = function(f)
        Health(f)
        if DF.UpdateReducedMaxHealth then DF:UpdateReducedMaxHealth(f) end
    end,
    UNIT_POWER_UPDATE = Power,
    UNIT_MAXPOWER = Power,
    UNIT_DISPLAYPOWER = function(f)
        if DF.ApplyResourceBarLayout then DF:ApplyResourceBarLayout(f) end
        Power(f)
    end,
    UNIT_AURA = function(f)
        if DF.UpdateAuras then DF:UpdateAuras(f) end
        if DF.UpdateDefensiveBar then DF:UpdateDefensiveBar(f) end



        if DF.UpdateDispelOverlay then pcall(DF.UpdateDispelOverlay, DF, f) end
    end,
    UNIT_NAME_UPDATE = function(f)
        if DF.UpdateName then DF:UpdateName(f) end
        if DF.UpdateFrameBorderUnitColor then DF:UpdateFrameBorderUnitColor(f) end
        TD(f, "name")
    end,
    UNIT_FACTION = Identity,
    UNIT_FLAGS = Identity,
    UNIT_CONNECTION = Identity,
    PLAYER_FLAGS_CHANGED = function(f) TD(f, "all") end,
    UNIT_LEVEL = function(f) TD(f, "name") end,
    UNIT_CLASSIFICATION_CHANGED = function(f) TD(f, "name") end,
    UNIT_ABSORB_AMOUNT_CHANGED = function(f) if DF.UpdateAbsorb then DF:UpdateAbsorb(f) end end,
    UNIT_HEAL_ABSORB_AMOUNT_CHANGED = function(f) if DF.UpdateHealAbsorb then DF:UpdateHealAbsorb(f) end end,
    UNIT_HEAL_PREDICTION = function(f) if DF.UpdateHealPrediction then DF:UpdateHealPrediction(f) end end,
    UNIT_THREAT_SITUATION_UPDATE = function(f) if DF.UpdateHighlights then DF:UpdateHighlights(f) end end,
    UNIT_TARGETABLE_CHANGED = function(f) if UF.Boss then UF.Boss:Settle(f) end end,
}

function Units.OnEvent(self, event, unit)
    if not self:IsVisible() then return end
    if event == "UNIT_ENTERED_VEHICLE" or event == "UNIT_EXITED_VEHICLE" then
        if unit == "player" then Units:UpdateVehicle(self) end
        return
    end
    if event == "UNIT_PET" then

        if unit == "player" then Units:QueueFullRefresh(self) end
        return
    end



    if unit and unit ~= self.unit then
        if unit == "player" and self.dfUFUnit == "player"
            and (event == "UNIT_POWER_UPDATE" or event == "UNIT_MAXPOWER")
            and DF.UpdateManaStrip then
            DF:UpdateManaStrip(self)
        end
        return
    end
    local h = HANDLERS[event]
    if h then h(self, unit) end
    Elements("OnUnitEvent", self, event, unit)
end




function Units:SetEventsEnabled(f, on)
    on = on and true or false
    if f.dfUFEventsOn == on then return end
    f.dfUFEventsOn = on
    local unit = f.dfUFUnit
    if POLLED[unit] then
        if on then Units:StartTicker(f) else Units:StopTicker(f) end
        return
    end



    local token = f.unit or unit
    for _, ev in ipairs(Units:EventsFor(unit)) do
        if on then
            local pair = VEHICLE_PAIR[unit]
            if pair then
                pcall(f.RegisterUnitEvent, f, ev, pair[1], pair[2])
            else
                pcall(f.RegisterUnitEvent, f, ev, token)
            end
        else
            pcall(f.UnregisterEvent, f, ev)
        end
    end
end







function Units:RepaintIdentityLight(f)
    if DF.UpdateUnitFrame then DF:UpdateUnitFrame(f, "PolledSecretGUID") end
    TD(f, "all")
end











local function PortraitDead(f)
    if UF.Portrait and UF.Portrait.UpdateDead then UF.Portrait:UpdateDead(f) end
end

function Units:TickPolled(f, force)
    if not f:IsVisible() then return end
    local guid = UnitGUID(f.unit)
    local secret = IsSecret(guid)
    if force then
        f.dfUFLastGUID = (not secret) and guid or nil
        Units:FullRefresh(f)
    elseif secret then
        f.dfUFLastGUID = nil
        Units:RepaintIdentityLight(f)
        PortraitDead(f)
    elseif guid == nil or guid ~= f.dfUFLastGUID then
        f.dfUFLastGUID = guid
        Units:FullRefresh(f)
    else
        Units:RepaintValues(f)
        PortraitDead(f)
    end
end


function Units:RepollPolled(f)
    if not f then return end
    f.dfUFLastGUID = nil
    if f:IsVisible() then Units:TickPolled(f, true) end
end

function Units:StartTicker(f)
    if f.dfUFTicker then return end
    f.dfUFLastGUID = nil
    Units:TickPolled(f, true)
    f.dfUFTicker = C_Timer.NewTicker(UF.TOT_INTERVAL, function() Units:TickPolled(f) end)
end

function Units:StopTicker(f)
    if f.dfUFTicker then
        f.dfUFTicker:Cancel()
        f.dfUFTicker = nil
    end
    f.dfUFLastGUID = nil
end







function Units:InVehicle()
    local inVehicle = UnitHasVehicleUI and UnitHasVehicleUI("player")
    if IsSecret(inVehicle) then inVehicle = false end

    return (inVehicle and UnitExists("vehicle")) and true or false
end


function Units:DisplayUnit(base)
    if not VEHICLE[base] or not Units:InVehicle() then return base end
    if base == "player" then return "vehicle" end
    return "player"
end

function Units:UpdateVehicle(f)
    local want = Units:DisplayUnit(f.dfUFUnit or "player")
    if f.unit ~= want then
        f.unit = want
        UF.Debug("%s frame shows %s", tostring(f.dfUFUnit), want)
        Elements("OnUnitChanged", f)
        Units:QueueFullRefresh(f)
    end
end




function Units:ApplyLayout(f)
    if not f or InCombatLockdown() then return end
    if DF.ApplyFrameLayout then DF:ApplyFrameLayout(f) end
    local db = f.dfDB


    if f.dfUFSlot then f:SetScale(1) else f:SetScale((db and db.frameScale) or 1) end
    Elements("Layout", f)
end

function Units:ApplyPosition(f)
    if not f or InCombatLockdown() then return end

    if f.dfUFSlot then
        if UF.Boss then UF.Boss:ApplyPosition() end
        return
    end
    Units:PlaceAt(f, UF:GetPositionRecord(f.dfUFUnit))
end



function Units:PlaceAt(f, pos)
    if not f or type(pos) ~= "table" then return end
    local Lib = UF.Mover and UF.Mover.lib
    if Lib and Lib.ApplyPosition then
        Lib.ApplyPosition(f, pos)
        return
    end


    local ratio = f:GetEffectiveScale() / UIParent:GetEffectiveScale()
    if not ratio or ratio == 0 then ratio = 1 end
    f:ClearAllPoints()
    f:SetPoint(pos.point or "CENTER", UIParent, "CENTER", (pos.x or 0) / ratio, (pos.y or 0) / ratio)
end







function Units:GetParent()
    if Units.parent then return Units.parent end
    local p = CreateFrame("Frame", "DandersUnitFramesParent", UIParent, "SecureHandlerStateTemplate")
    p:SetAllPoints(UIParent)
    Units.parent = p
    return p
end


Units.holders = Units.holders or {}
function Units:GetHolder(unit)
    local h = Units.holders[unit]
    if h then return h end
    h = CreateFrame("Frame", FRAME_NAMES[unit] .. "Holder", Units:GetParent(), "SecureHandlerStateTemplate")
    h:SetAllPoints(Units:GetParent())
    Units.holders[unit] = h
    return h
end










function Units:VisibilityMacro(unit)
    local db = UF:GetUnitDB(unit)
    local parts = {}
    local function add(s) parts[#parts + 1] = s end
    if db.visHidePetBattle ~= false then add("[petbattle] hide") end
    if unit == "player" and db.visHideVehicle then add("[vehicleui] hide") end
    if db.visHideMounted then add("[mounted] hide") end
    if db.visHideSkyriding then add("[bonusbar:5] hide") end


    if db.visHideResting then add("[resting] hide") end
    if db.visAlways ~= false then
        add("show")
    else
        if db.visCombat then add("[combat] show") end
        if db.visNoCombat then add("[nocombat] show") end
        if db.visGroup then add("[group] show") end

        if db.visParty then add("[group:party,nogroup:raid] show") end
        if db.visRaid then add("[group:raid] show") end
        if db.visResting then add("[resting] show") end
        if db.visSolo then add("[nogroup] show") end
        if unit == "player" then
            if db.visHasTarget then add("[@target,exists] show") end
            if db.visHasEnemyTarget then add("[@target,harm] show") end
        end
        local inInstance = db.visInstance and IsInInstance and IsInInstance()
        if inInstance and not IsSecret(inInstance) then add("show") else add("hide") end
    end
    return table.concat(parts, "; ")
end

function Units:ApplyVisibility(f)
    if not f then return end
    local unit = f.dfUFUnit
    local h = Units.holders[unit]
    if not h then return end
    local macro = Units:VisibilityMacro(unit)
    if h.dfUFVisMacro == macro then return end
    UF:RunOutOfCombat("visibility:" .. unit, function()
        RegisterStateDriver(h, "visibility", macro)
        h.dfUFVisMacro = macro
        UF.Debug("%s visibility: %s", unit, macro)
    end)
end

local function OnShow(self)


    local hadTicker = self.dfUFTicker
    Units:SetEventsEnabled(self, true)
    if VEHICLE[self.dfUFUnit] then Units:UpdateVehicle(self) end
    if self.dfUFSlot and UF.Boss then UF.Boss:NoteIdentity(self) end
    Elements("SetActive", self, true)
    if not (POLLED[self.dfUFUnit] and self.dfUFTicker and not hadTicker) then
        Units:FullRefresh(self)
    end
end

local function OnHide(self)
    Units:SetEventsEnabled(self, false)
    Elements("SetActive", self, false)
    self.dfUFLastGUID = nil
end




function Units:Build(key, unit, token, name, parent, slot)

    local db = UF.FrameDB and UF:FrameDB(unit) or UF:GetUnitDB(unit)
    local f = CreateFrame("Button", name, parent,
        "DandersUnitButtonTemplate,SecureUnitButtonTemplate")
    DF:InitStandaloneFrame(f, db)
    f.dfUFUnit = unit
    f.dfUFKey = key
    f.dfUFSlot = slot

    f.dfAuraRowPlacement = UF.AuraRowPlacement

    f.dfOnElementAppearance = UF.OnElementAppearance

    f.dfBuffPurgeable = UF.BuffPurgeable

    f.dfHighlightShape = UF.Indicators and UF.Indicators.HighlightShape or nil

    f.dfTDAnchorSpot = UF.Rings and UF.Rings.AnchorSpot or nil
    f.dfHoverHook = UF.OnHover
    UF:StampDesigners(f, db)
    f.dfMirrorText = UF.IsTextMirrored and UF:IsTextMirrored(unit) or false
    if VEHICLE[unit] then f:SetAttribute("toggleForVehicle", true) end
    f:SetAttribute("unit", token)
    f.unit = f.unit or token
    if WATCHED[unit] then


        f:Hide()
        RegisterUnitWatch(f)
    end
    f:HookScript("OnShow", OnShow)
    f:HookScript("OnHide", OnHide)
    f:SetScript("OnEvent", Units.OnEvent)
    if ClickCastFrames then ClickCastFrames[f] = true end



    if DF.ClickCast and DF.ClickCast.RefreshFrameScope then DF.ClickCast:RefreshFrameScope(f) end
    if RANGED[unit] and DF.RegisterRangeFrame then DF:RegisterRangeFrame(f) end
    UF.frames[key] = f
    Elements("Attach", f)
    return f
end

function Units:Spawn(unit)

    if unit == "boss" then return UF.Boss and UF.Boss:Spawn() or nil end
    if UF.frames[unit] then return UF.frames[unit] end
    if not FRAME_NAMES[unit] then
        DF:DebugError("UF", "Spawn: no frame for unit %s", tostring(unit))
        return nil
    end
    if InCombatLockdown() then
        DF:DebugWarn("UF", "Spawn %s: in combat, cannot create a secure frame", unit)
        return nil
    end
    local f = Units:Build(unit, unit, unit, FRAME_NAMES[unit], Units:GetHolder(unit))
    Units:ApplyLayout(f)
    Units:ApplyPosition(f)
    Units:ApplyVisibility(f)
    if f:IsVisible() then OnShow(f) end
    UF.Debug("spawned %s", unit)
    return f
end


function Units:SpawnAll()
    for _, unit in ipairs(UF.SPAWNED_UNITS) do
        local src = UF:GetUnitDB(unit).source
        if src == nil or src == "DF" then Units:Spawn(unit) end
    end
end




function Units:OnDriverEvent(event, unit)
    local frames = UF.frames
    if event == "PLAYER_TARGET_CHANGED" then
        local t = frames.target
        if t and t:IsVisible() then Units:FullRefresh(t) end
        Units:RepollPolled(frames.targettarget)

        if DF.UpdateHighlights then
            for _, f in pairs(frames) do
                if f:IsVisible() then DF:UpdateHighlights(f) end
            end
        end
    elseif event == "PLAYER_FOCUS_CHANGED" then
        local fc = frames.focus
        if fc and fc:IsVisible() then Units:FullRefresh(fc) end
        Units:RepollPolled(frames.focustarget)
    elseif event == "PLAYER_ENTERING_WORLD" or event == "ZONE_CHANGED_NEW_AREA" then

        for _, f in pairs(frames) do Units:ApplyVisibility(f) end
        Units:SweepFrameFade()
    elseif event == "PLAYER_REGEN_DISABLED" or event == "PLAYER_REGEN_ENABLED" then
        Units:SweepFrameFade()
        for _, f in pairs(frames) do
            if f:IsVisible() then Elements("OnUnitEvent", f, event, nil) end
        end
    elseif event == "UNIT_TARGET" then


        if unit == "target" then Units:RepollPolled(frames.targettarget) end
        if unit == "focus" then Units:RepollPolled(frames.focustarget) end
    elseif event == "RAID_TARGET_UPDATE" then
        if DF.UpdateRaidTargetIcon then
            for _, f in pairs(frames) do
                if f:IsVisible() then DF:UpdateRaidTargetIcon(f) end
            end
        end
    end
end







function Units:SweepFrameFade()
    if not DF.UpdateFrameAppearance then return end
    for _, f in pairs(UF.frames) do
        local db = f.dfDB
        if db and db.frameFadeSplitCombat and f:IsVisible() then
            if DF.RefreshFrameFadeOn then DF.RefreshFrameFadeOn(f) else DF:UpdateFrameAppearance(f) end
        end
    end
end

if CreateFrame then
    local driver = CreateFrame("Frame")


    for _, ev in ipairs({ "PLAYER_TARGET_CHANGED", "PLAYER_FOCUS_CHANGED", "PLAYER_ENTERING_WORLD",
                          "ZONE_CHANGED_NEW_AREA", "PLAYER_REGEN_DISABLED", "PLAYER_REGEN_ENABLED",
                          "RAID_TARGET_UPDATE" }) do
        pcall(driver.RegisterEvent, driver, ev)
    end
    if driver.RegisterUnitEvent then
        pcall(driver.RegisterUnitEvent, driver, "UNIT_TARGET", "target", "focus")
    end
    driver:SetScript("OnEvent", function(_, event, unit) Units:OnDriverEvent(event, unit) end)
    Units.driver = driver
end
