local addonName, UF = ...


































local DF = DandersFrames
if not DF then return end

local ipairs, pairs, type, pcall = ipairs, pairs, type, pcall
local InCombatLockdown = InCombatLockdown

local BH = {}
UF.BlizzardHide = BH

BH.OWNER = "DandersFrames_UnitFrames"


BH.FRAMES = {
    player = { "PlayerFrame" },
    target = { "TargetFrame" },
    targettarget = { "TargetFrameToT" },



    focus = { "FocusFrame" },
    focustarget = { "FocusFrameToT" },


    pet = { "PetFrame" },
}



BH.BOSS_CONTAINER = "BossTargetFrameContainer"
BH.BOSS_FRAME = "Boss%dTargetFrame"


function BH:BossFrameCount()
    local n = tonumber(MAX_BOSS_FRAMES)
    if not n or n < (UF.BOSS_COUNT or 5) then n = UF.BOSS_COUNT or 5 end
    return n
end

function BH:BossFrameNames()
    local list = {}
    for i = 1, BH:BossFrameCount() do list[#list + 1] = string.format(BH.BOSS_FRAME, i) end
    return list
end











BH.PLAYER_CLASS_BARS = {
    DemonHunterSoulFragmentsBar = "DEMONHUNTER",
    EvokerEbonMightBar = "EVOKER",
    MonkStaggerBar = "MONK",
    AlternatePowerBar = "ANY",
}







BH.CASTBAR = "PlayerCastingBarFrame"


local CHILD_KEYS = { "healthbar", "manabar", "spellbar", "powerBarAlt", "totFrame" }

BH.hidden = {}
BH.watched = {}
BH.strays = {}


local fallbackParent

function BH:ShouldHide(unit)
    local src = UF:GetUnitDB(unit).source
    return src == nil or src == "DF" or src == "Hidden"
end

local function Unregister(obj)
    if type(obj) == "table" and obj.UnregisterAllEvents then pcall(obj.UnregisterAllEvents, obj) end
end

function BH:StripFrame(frame)
    local helpers = DF.BlizzardHide
    if helpers and helpers.StripEvents and frame.unit then
        helpers.StripEvents(frame, true)
    else
        Unregister(frame)
    end
    for _, key in ipairs(CHILD_KEYS) do
        Unregister(frame[key])
    end
end

local function Reparent(frame)
    local helpers = DF.BlizzardHide
    if helpers and helpers.Reparent then
        helpers.Reparent(frame)
    else
        if not fallbackParent then
            fallbackParent = CreateFrame("Frame")
            fallbackParent:Hide()
        end
        frame:SetParent(fallbackParent)
        frame:Hide()
    end
    BH.hidden[frame] = frame:GetParent()
end

local sweepQueued, editModeWatched = false, false

local function EditModeOpen()
    return EditModeManagerFrame and EditModeManagerFrame:IsShown() and true or false
end




function BH:SweepStrays()
    sweepQueued = false
    if EditModeOpen() then return end
    for frame in pairs(BH.strays) do
        BH.strays[frame] = nil
        if frame:GetParent() ~= BH.hidden[frame] then
            UF:RunOutOfCombat("rehide:" .. tostring(frame:GetName()), function() Reparent(frame) end)
        end
    end
end



local function QueueSweep()
    if sweepQueued then return end
    sweepQueued = true
    C_Timer.After(0, function() BH:SweepStrays() end)
end

local function Watch(frame)
    if BH.watched[frame] then return end
    BH.watched[frame] = true
    hooksecurefunc(frame, "SetParent", function(self, parent)
        if parent == BH.hidden[self] then return end
        BH.strays[self] = true
        QueueSweep()
    end)
    if not editModeWatched and EventRegistry and EventRegistry.RegisterCallback then
        editModeWatched = true
        EventRegistry:RegisterCallback("EditMode.Exit", QueueSweep, BH)
    end
end


function BH:HideFrame(name)
    local frame = _G[name]
    if type(frame) ~= "table" then return false end
    if InCombatLockdown() then return false end
    BH:StripFrame(frame)
    Reparent(frame)
    Watch(frame)
    UF.Debug("hid Blizzard %s", name)
    return true
end



function BH:HideBoss()
    if InCombatLockdown() then return false end
    for _, name in ipairs(BH:BossFrameNames()) do
        local frame = _G[name]
        if type(frame) == "table" then
            BH:StripFrame(frame)
            if frame.Hide then pcall(frame.Hide, frame) end
        end
    end
    local c = _G[BH.BOSS_CONTAINER]
    if type(c) == "table" then
        Reparent(c)
        Watch(c)
    end
    UF.Debug("hid Blizzard boss frames")
    return true
end


function BH:SilencePlayerClassBars()
    for name in pairs(BH.PLAYER_CLASS_BARS) do
        Unregister(_G[name])
    end
end


function BH:HideUnit(unit)
    if unit == "boss" then
        if DF.ClaimBlizzardFrame then
            DF:ClaimBlizzardFrame(BH.BOSS_CONTAINER, BH.OWNER)
            for _, name in ipairs(BH:BossFrameNames()) do DF:ClaimBlizzardFrame(name, BH.OWNER) end
        end
        UF:RunOutOfCombat("hide:boss", function() BH:HideBoss() end)
        return
    end
    local names = BH.FRAMES[unit]
    if not names then return end
    for _, name in ipairs(names) do
        if DF.ClaimBlizzardFrame then DF:ClaimBlizzardFrame(name, BH.OWNER) end
        UF:RunOutOfCombat("hide:" .. name, function() BH:HideFrame(name) end)
    end
    if unit == "player" then BH:SilencePlayerClassBars() end
end


function BH:OwnPlayerCastBar()
    local db = UF:GetUnitDB("player")
    local src = db.source
    return (src == nil or src == "DF") and db.castbarEnabled and true or false
end

function BH:ShouldHideCastBar()
    local g = UF:GetGlobalDB()
    local v = g and g.hideBlizzardCastbar
    if v == true or v == false then return v end
    return BH:OwnPlayerCastBar()
end

function BH:ApplyAll()
    for _, unit in ipairs(UF.SPAWNED_UNITS) do
        if BH:ShouldHide(unit) then BH:HideUnit(unit) end
    end
    if BH:ShouldHideCastBar() then
        UF:RunOutOfCombat("hide:" .. BH.CASTBAR, function() BH:HideFrame(BH.CASTBAR) end)
    end
end
