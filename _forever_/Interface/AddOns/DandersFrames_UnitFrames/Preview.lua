local addonName, UF = ...


































local DF = DandersFrames
if not DF then return end

local pairs, ipairs, type, pcall, tonumber = pairs, ipairs, type, pcall, tonumber
local sin, max, min, floor, pi = math.sin, math.max, math.min, math.floor, math.pi

local P = { owners = {}, frames = {}, shown = false, LEVEL_ABOVE_LIVE = 100 }
UF.Preview = P







local function Base()
    return {
        index = 1, name = "?", class = nil, role = nil, specID = 0,
        healthPercent = 1, maxHealth = 100000, currentHealth = 100000,
        powerPercent = 0.8, absorbPercent = 0, reducedMaxPct = 0,
        healAbsorbPercent = 0, healPredictionPercent = 0,
        status = nil, outOfRange = false, isLeader = false, isAssist = false,
        raidTarget = nil, dispelType = nil, centerStatus = nil,
        isMainTank = false, isMainAssist = false, isAFK = false, isPhased = false,
        inVehicle = false, isBGCarrier = false, isInCombat = false,
        targetName = nil, reaction = 5, isTapped = nil, level = nil, classification = nil,
        showDefensive = false, showMissingBuff = false, showReadyCheck = false, showPing = false,
    }
end

local function SetHealth(t, pct)
    t.healthPercent = pct
    t.currentHealth = floor(pct * t.maxHealth)
end

function P:PlayerName()
    local name = UnitName and UnitName("player")
    if type(name) ~= "string" or (issecretvalue and issecretvalue(name)) then name = "Player" end
    return name
end

function P:PlayerClass()
    local class
    if UnitClass then class = select(2, UnitClass("player")) end
    if type(class) ~= "string" or (issecretvalue and issecretvalue(class)) then class = "WARRIOR" end
    return class
end


P.BOSS_HEALTH = { 0.92, 0.71, 0.55, 0.38, 0.2, 0.84, 0.63, 0.47 }






function P:TestDB()
    return (UF.GetTestDB and UF:GetTestDB()) or UF.TestDefaults or {}
end


function P:TestOn(key)
    return P:TestDB()[key] ~= false
end

P.REACTION = { hostile = 2, neutral = 4, friendly = 5 }


P.CLASSIFICATIONS = { normal = true, elite = true, rare = true, rareelite = true, worldboss = true }

P.RAID_TARGET = { target = 8, focus = 7 }



function P:AnimatedHealth(base, index)
    if not P.animPhase then return base end
    local wave = sin((P.animPhase + ((index or 1) * 0.13) % 1) * pi * 2)
    return max(0.1, min(1, base + wave * 0.15))
end


function P:ApplyTestSettings(t, unit, slot)
    local tdb = P:TestDB()
    if unit == "target" then
        local c = tdb.classification
        if P.CLASSIFICATIONS[c] then t.classification = (c ~= "normal") and c or nil end
        t.reaction = P.REACTION[tdb.reaction] or t.reaction
    end
    if tdb.showRaidTarget ~= false then
        if unit == "boss" then t.raidTarget = slot or 1 else t.raidTarget = P.RAID_TARGET[unit] end
    end
    if unit == "player" then
        t.isLeader = tdb.showLeader ~= false
        t.isInCombat = tdb.showCombat ~= false
    end
    local base = t.healthPercent
    if tdb.fixedHealth then
        local pct = tonumber(tdb.healthPercent) or 75
        base = max(0.01, min(1, pct / 100))
    end
    t.baseHealth = base
    SetHealth(t, tdb.testAnimateHealth and P:AnimatedHealth(base, t.index) or base)
end



function P:TestData(unit, slot)
    local t = Base()
    local me, myClass = P:PlayerName(), P:PlayerClass()
    local lvl = (UnitLevel and UnitLevel("player")) or 80
    if type(lvl) ~= "number" or (issecretvalue and issecretvalue(lvl)) then lvl = 80 end
    if unit == "player" or unit == "targettarget" or unit == "focustarget" then
        t.name, t.class, t.role = me, myClass, "DAMAGER"
        t.level = lvl
        SetHealth(t, 0.85)
        if unit == "player" then

            t.absorbPercent, t.healAbsorbPercent, t.healPredictionPercent = 0.10, 0.08, 0.10
        end
    elseif unit == "target" then
        t.index = 2
        t.name, t.reaction, t.classification = "Training Dummy", 2, "elite"
        t.level = lvl + 1
        SetHealth(t, 0.62)
        t.powerPercent = 0.4
        t.targetName = me
    elseif unit == "focus" then
        t.index = 3
        t.name, t.reaction, t.classification = "Ember Root", 2, "rare"
        t.level = lvl
        SetHealth(t, 0.35)
        t.powerPercent = 0.9
        t.targetName = me
    elseif unit == "pet" then
        t.index = 4
        t.name, t.reaction = "Wolf", 5
        t.level = lvl
        SetHealth(t, 0.9)
        t.powerPercent = 0.6
    elseif unit == "boss" then


        slot = slot or 1
        t.index = 4 + slot
        local L = DF.L
        t.name = string.format("%s %d", (L and L["Boss"]) or "Boss", slot)
        t.reaction, t.classification, t.level = 2, "worldboss", -1
        SetHealth(t, P.BOSS_HEALTH[slot] or 0.5)
        t.powerPercent = 0.5
        t.targetName = me
    end

    if unit ~= "player" and unit ~= "targettarget" and unit ~= "focustarget" then
        t.absorbPercent, t.healAbsorbPercent, t.healPredictionPercent = 0.12, 0.08, 0.10
    end
    P:ApplyTestSettings(t, unit, slot)
    return t
end

















P.TEST_KEYS = {
    testShowAuras = true, testBuffCount = true, testDebuffCount = true,
    testShowAbsorbs = true, testShowHealPrediction = true,
    testShowStatusIcons = true, testAnimateHealth = true,
    testShowSelection = true, testShowAggro = true,
    testShowLabels = true, testShowAuraDesigner = true,
}






P.SELECTED_UNIT = "pet"





local previewDBs = {}
function P:PreviewDB(unit)
    local db = UF:GetUnitDB(unit)
    local cached = previewDBs[unit]
    if cached and cached.src == db then return cached.proxy end
    local proxy = setmetatable({}, {
        __index = function(_, key)
            if P.TEST_KEYS[key] then
                local v = P:TestDB()[key]
                if v ~= nil then return v end
            end

            local R = UF.Rings
            if R then
                local handled, v = R.FrameValue(db, key)
                if handled then return v end
            end
            return db[key]
        end,
        __newindex = function(_, key, value) db[key] = value end,
    })
    previewDBs[unit] = { src = db, proxy = proxy }
    return proxy
end







P.AURA_SEEDS = { target = 4, focus = 2, pet = 3, targettarget = 1, focustarget = 5 }




function P:IsActive()
    for _, wanted in pairs(P.owners) do
        if wanted then return true end
    end
    return false
end

function P:IsOwnedBy(owner) return P.owners[owner] and true or false end

function P:SetOwner(owner, wanted)
    local had = P.owners[owner] and true or false
    P.owners[owner] = wanted and true or nil
    if P.shown and P:IsActive() and had ~= (wanted and true or false) then



        P:Refresh()
    else
        P:Reconcile()
    end
end

function P:Reconcile()
    local want = P:IsActive()
    if want and not P.shown then P:Show()
    elseif not want and P.shown then P:Hide() end
end




P.listeners = {}



function P:AddListener(fn)
    if type(fn) == "function" then P.listeners[#P.listeners + 1] = fn end
end

local function Notify(on, reason)
    for _, fn in ipairs(P.listeners) do pcall(fn, on, reason) end
    if DF.GUI and DF.GUI.UpdateTestButtonState then DF.GUI.UpdateTestButtonState() end
end

function P:IsTestMode() return P:IsOwnedBy("test") end



local function GroupTestOwned()
    if not DF.IsTestModeOwnedBy then return false end
    return DF:IsTestModeOwnedBy("party", "user") or DF:IsTestModeOwnedBy("raid", "user")
end

local function ReleaseGroupTest()



    local panel = DF.TestPanel
    if panel and panel.IsShown and panel:IsShown() then
        local st = panel.state
        if not (st and st.modeId == "units") then panel:Hide() end
    end
    if DF.SetTestModeOwner and GroupTestOwned() then
        DF:SetTestModeOwner("party", "user", false, true)
        DF:SetTestModeOwner("raid", "user", false, true)
    end
end




function P:SetTestMode(on, reason)
    on = on and true or false
    if on == P:IsTestMode() then return true end
    if on and InCombatLockdown and InCombatLockdown() then
        local L = DF.L
        if DF.Say and L then DF:Say(L["Cannot enter test mode during combat."]) end
        return false
    end
    if on then
        P.releasingGroup = true
        ReleaseGroupTest()
        P.releasingGroup = nil
    end
    P:SetOwner("test", on)
    Notify(on, reason or "user")
    return true
end



local function OnGroupOwner(_, scope, owner, wanted)
    if P.releasingGroup or owner ~= "user" or not wanted then return end
    if P:IsTestMode() then P:SetTestMode(false, "group") end
end



function P:OnCombat()
    if not P:IsTestMode() then return end
    P:SetTestMode(false, "combat")
    local L = DF.L
    if DF.Say and L then DF:Say(L["Test mode ended — entering combat."]) end
end

function P:Init()
    if P.initialised then return end
    P.initialised = true
    if hooksecurefunc and type(DF.SetTestModeOwner) == "function" then
        hooksecurefunc(DF, "SetTestModeOwner", OnGroupOwner)
    end


    local Engine = DF.AuraDesigner and DF.AuraDesigner.Engine
    if hooksecurefunc and Engine and type(Engine.ForceRefreshAllFrames) == "function" then
        hooksecurefunc(Engine, "ForceRefreshAllFrames", function() P:RefreshAuraDesigner() end)
    end
    if CreateFrame then
        local ev = CreateFrame("Frame")
        ev:RegisterEvent("PLAYER_REGEN_DISABLED")
        ev:SetScript("OnEvent", function() P:OnCombat() end)
        P.eventFrame = ev
    end
end




P.SHOW_KEY = { player = "showPlayer", target = "showTarget", targettarget = "showTargetTarget",
               focus = "showFocus", focustarget = "showFocusTarget", pet = "showPet" }
function P:UnitWanted(unit)
    if P:IsOwnedBy("unlock") then return true end
    local key = P.SHOW_KEY[unit]
    return not key or P:TestOn(key)
end




function P:GetParent()
    if P.parent then return P.parent end
    local p = CreateFrame("Frame", "DandersUnitFramesPreview", UIParent)
    p:SetAllPoints(UIParent)






    local live = UF.Units and UF.Units.parent
    if live then
        p:SetFrameStrata(live:GetFrameStrata())
        p:SetFrameLevel(live:GetFrameLevel() + P.LEVEL_ABOVE_LIVE)
    end
    P.parent = p
    return p
end

local function OnEnter(self)
    self.dfIsHovered = true
    if DF.UpdateHighlights then DF:UpdateHighlights(self) end
    if DF.OnFrameHoverChanged then DF:OnFrameHoverChanged(self, true) end
end

local function OnLeave(self)
    self.dfIsHovered = false
    if DF.UpdateHighlights then DF:UpdateHighlights(self) end
    if DF.OnFrameHoverChanged then DF:OnFrameHoverChanged(self, false) end
end






local function OnClick(self, button)
    local TL = DF.TestLabels
    if TL and TL.HandleClick then TL:HandleClick(self, button) end
end



function P:Build(unit, name, parent, slot)
    local db = P:PreviewDB(unit)
    local f = CreateFrame("Button", name, parent)


    f.dfIsTestFrame = true
    f.dfIsDandersFrame = true
    f.dfPreview = true
    f.dfStandalone = true
    f.dfDB = db
    f.dfUFUnit = unit
    f.dfUFSlot = slot
    f.dfUFPreview = true
    f.isRaidFrame = false
    f.unit = slot and (unit .. slot) or unit
    f.dfTestData = P:TestData(unit, slot)
    f.dfTestAuraSeed = P.AURA_SEEDS[unit]

    f.dfAuraRowPlacement = UF.AuraRowPlacement

    f.dfOnElementAppearance = UF.OnElementAppearance

    f.dfBuffPurgeable = UF.BuffPurgeable

    f.dfHighlightShape = UF.Indicators and UF.Indicators.HighlightShape or nil

    f.dfTDAnchorSpot = UF.Rings and UF.Rings.AnchorSpot or nil
    f.dfHoverHook = UF.OnHover
    f.index = f.dfTestData.index
    f.dfTestSelected = (unit == P.SELECTED_UNIT)
    f:EnableMouse(true)
    if DF.CreateFrameElements then DF:CreateFrameElements(f, false) end
    if DF.ApplyFrameStyle then DF:ApplyFrameStyle(f) end
    if DF.InitStandaloneFrame then DF:InitStandaloneFrame(f, db) end


    if UF.Elements then UF.Elements:Call("Attach", f) end
    f:SetScript("OnEnter", OnEnter)
    f:SetScript("OnLeave", OnLeave)
    f:SetScript("OnClick", OnClick)
    f:Hide()
    return f
end

function P:Acquire(unit)
    local f = P.frames[unit]
    if f then return f end
    local names = UF.Units and UF.Units.FRAME_NAMES
    f = P:Build(unit, names and names[unit] and (names[unit] .. "Preview") or nil, P:GetParent())
    P.frames[unit] = f
    return f
end

function P:ApplyPosition(unit)
    local f = P.frames[unit]
    if not f or not UF.Units then return end
    UF.Units:PlaceAt(f, UF:GetPositionRecord(unit))
end



function P:Paint(f)
    local db = P:PreviewDB(f.dfUFUnit)
    f.dfDB = db
    UF:StampDesigners(f, db)
    f.dfMirrorText = UF.IsTextMirrored and UF:IsTextMirrored(f.dfUFUnit) or false
    f.dfTestData = P:TestData(f.dfUFUnit, f.dfUFSlot)
    if DF.ApplyFrameLayout then DF:ApplyFrameLayout(f) end
    if f.dfUFSlot then

        f:SetScale(1)
    else
        f:SetScale(db.frameScale or 1)
        P:ApplyPosition(f.dfUFUnit)
    end
    if DF._optionsAddonLoaded and DF.UpdateTestFrame then
        DF:UpdateTestFrame(f, f.index)
    elseif DF.FullFrameRefresh then
        DF:FullFrameRefresh(f)
    end

    if UF.Elements then UF.Elements:Call("Preview", f) end
end



function P:Units()
    local list = {}
    for _, unit in ipairs(UF.SPAWNED_UNITS) do
        if unit ~= "boss" and UF.frames[unit] then list[#list + 1] = unit end
    end
    return list
end

local function FadeLive(alpha)
    local holders = UF.Units and UF.Units.holders
    for _, h in pairs(holders or {}) do h:SetAlpha(alpha) end
end






local function EachShownFrame(fn)
    for _, f in pairs(P.frames) do
        if f:IsShown() then fn(f) end
    end
    local boss = UF.Boss and UF.Boss.preview
    for _, f in pairs(boss or {}) do
        if f:IsShown() then fn(f) end
    end
end

local function AnimateFrame(f)
    local d = f.dfTestData
    if not (d and d.baseHealth) then return end
    SetHealth(d, P:AnimatedHealth(d.baseHealth, d.index))
    if DF.UpdateTestFrameHealthOnly then DF:UpdateTestFrameHealthOnly(f, f.index) end
end


















function P:AuraDesignerWanted(f)
    local db = f.dfDB
    if not (db and db.testShowAuraDesigner) then return false end
    if not (DF.IsAuraDesignerEnabled and DF:IsAuraDesignerEnabled(f)) then return false end
    return not (DF.IsTestFrameDead and DF:IsTestFrameDead(f))
end

function P:SyncAuraDesigner(f)
    local Factory = DF.AuraDesigner and DF.AuraDesigner.Factory
    if not Factory then return end
    local db = P:PreviewDB(f.dfUFUnit)
    f.dfDB = db

    UF:StampDesigners(f, db)
    if P:AuraDesignerWanted(f) then
        Factory:SyncFrame(f)
    else
        Factory:ClearFrame(f)
    end

    if DF.UpdateAuraDesignerAppearance then DF:UpdateAuraDesignerAppearance(f) end
    if DF.UpdateHealthBarAppearance then DF:UpdateHealthBarAppearance(f) end
end

function P:RefreshAuraDesigner()
    if not P.shown then return end
    EachShownFrame(function(f) P:SyncAuraDesigner(f) end)
end



function P:ClearAuraDesigner()
    local Factory = DF.AuraDesigner and DF.AuraDesigner.Factory
    if not Factory then return end
    local function Clear(f)
        if rawget(f, "dfADFactory") then Factory:ClearFrame(f) end
    end
    for _, f in pairs(P.frames) do Clear(f) end
    local boss = UF.Boss and UF.Boss.preview
    for _, f in pairs(boss or {}) do Clear(f) end
end

function P:AnimateStep()
    P.animPhase = ((P.animPhase or 0) + 0.02) % 1
    EachShownFrame(AnimateFrame)
end

function P:SyncAnimation()
    local want = (P.shown and P:TestDB().testAnimateHealth) and true or false
    if want and not P.animTicker and C_Timer and C_Timer.NewTicker then
        P.animPhase = 0
        P.animTicker = C_Timer.NewTicker(0.05, function() P:AnimateStep() end)
    elseif not want and P.animTicker then
        P.animTicker:Cancel()
        P.animTicker = nil
        P.animPhase = nil
    end
end




function P:RequestRefresh()
    if not P.shown or P.refreshQueued then return end
    P.refreshQueued = true
    C_Timer.After(0, function()
        P.refreshQueued = false
        P:Refresh()
    end)
end


function P:PaintUnits()
    for _, unit in ipairs(P:Units()) do
        if P:UnitWanted(unit) then
            local f = P:Acquire(unit)
            if not f:IsShown() then f:Show() end
            P:Paint(f)
        elseif P.frames[unit] then
            P.frames[unit]:Hide()
        end
    end
end

function P:Show()


    if not DF._optionsAddonLoaded and DF.EnsureOptionsLoaded and not InCombatLockdown() then
        DF:EnsureOptionsLoaded()
    end
    P.shown = true


    P:GetParent():Show()
    P:PaintUnits()
    if UF.Boss and UF.Boss.PreviewRefresh then UF.Boss:PreviewRefresh() end
    FadeLive(0)
    P:SyncAnimation()
    UF.Debug("preview on")
end

function P:Hide()
    P.shown = false
    P:SyncAnimation()
    for _, f in pairs(P.frames) do f:Hide() end
    if UF.Boss and UF.Boss.PreviewHide then UF.Boss:PreviewHide() end
    P:ClearAuraDesigner()
    if P.parent then P.parent:Hide() end
    FadeLive(1)


    if UF.RequestRefresh then UF:RequestRefresh() end
    UF.Debug("preview off")
end



function P:Refresh()
    if not P.shown then return end
    P:PaintUnits()
    if UF.Boss and UF.Boss.PreviewRefresh then UF.Boss:PreviewRefresh() end
    P:SyncAnimation()
end
